const assert = require('node:assert/strict')
const { execFileSync } = require('node:child_process')
const { mkdtempSync, mkdirSync, rmSync } = require('node:fs')
const os = require('node:os')
const path = require('node:path')
const { setTimeout: delay } = require('node:timers/promises')
const { test } = require('node:test')
const { SimulatedEngine } = require('../dist/main/main/adapters/simulated-engine.js')
const { TaskWorkflow } = require('../dist/main/main/application/task-workflow.js')
const { openDatabase } = require('../dist/main/main/storage/database.js')
const { Projects } = require('../dist/main/main/storage/projects.js')
const { Tasks } = require('../dist/main/main/storage/tasks.js')

function fixture(t) {
  const directory = mkdtempSync(path.join(os.tmpdir(), 'devrelay-workflow-'))
  t.after(() => rmSync(directory, { recursive: true, force: true }))
  const workspace = path.join(directory, 'workspace')
  mkdirSync(workspace)
  execFileSync('git', ['init', '-q', '-b', 'main', workspace])

  function open() {
    const db = openDatabase(path.join(directory, 'devrelay.sqlite'))
    const projects = new Projects(db)
    const engine = new SimulatedEngine()
    const tasks = new Tasks(db)
    const project = projects.add(workspace)
    const roles = projects.roles(project.id)
    const workflow = new TaskWorkflow(projects, tasks, engine, () => {})
    let closed = false

    function close() {
      if (closed) return
      engine.stop()
      db.close()
      closed = true
    }

    return {
      db,
      close,
      workflow,
      projectId: project.id,
      testChatId: roles.find((role) => role.kind === 'tester').chatId,
      draft(title) {
        return workflow.saveDraft({
          projectId: project.id,
          sourceChatId: roles.find((role) => role.kind === 'business').chatId,
          targetChatId: roles.find((role) => role.kind === 'developer').chatId,
          title,
          instructions: '模拟处理任务',
          acceptance: '记录执行结果',
        })
      },
      action(taskId, actionId) {
        return { projectId: project.id, taskId, revision: 1, actionId }
      },
      snapshot() {
        return workflow.snapshot(project.id)
      },
      attempts() {
        return db.prepare('SELECT id, task_id AS taskId FROM dispatch_attempts ORDER BY started_at').all()
      },
    }
  }
  return open
}

async function waitForResult(app, taskId) {
  const deadline = Date.now() + 5000
  while (Date.now() < deadline) {
    const result = app.snapshot().tasks.find((card) => card.id === taskId)?.result
    if (result) return result
    await delay(30)
  }
  assert.fail('未收到模拟执行结果')
}

test('并发确认同一版本只写入一次投递并获得同一回传', async (t) => {
  const app = fixture(t)()
  try {
    const taskId = app.draft('多人重复确认')
    const first = app.action(taskId, 'first')
    const second = app.action(taskId, 'second')
    await Promise.all([
      app.workflow.confirm(first),
      app.workflow.confirm(first),
      app.workflow.confirm(second),
    ])
    const [attempt] = app.attempts()
    assert.equal(app.attempts().length, 1)
    assert.equal(app.db.prepare('SELECT count(DISTINCT attempt_id) AS count FROM dispatch_confirmations')
      .get().count, 1)
    const result = await waitForResult(app, taskId)
    await app.workflow.confirm(app.action(taskId, 'after-result'))
    assert.deepEqual(app.attempts(), [attempt])
    assert.deepEqual(app.snapshot().tasks[0].result, result)
    assert.equal(app.db.prepare('SELECT count(*) AS count FROM task_results').get().count, 1)
  } finally {
    app.close()
  }
})

test('忙碌时的确认跨重启重放仍挂起，新的人工确认才投递', async (t) => {
  const open = fixture(t)
  const before = open()
  let action
  let other
  try {
    before.workflow.setSimulation({ projectId: before.projectId, state: 'waiting', chatId: before.testChatId })
    action = before.action(before.draft('保留挂起的草稿'), 'blocked')
    other = before.draft('另一张卡')
    await before.workflow.confirm(action)
    assert.equal(before.attempts().length, 0)
  } finally {
    before.close()
  }

  const after = open()
  try {
    after.workflow.restoreActiveDispatches()
    assert.equal(after.snapshot().activity.state, 'idle')
    assert.equal(after.snapshot().tasks[0].holdReason, '测试正在等待输入')
    await after.workflow.confirm(action)
    await assert.rejects(after.workflow.confirm(after.action(other, action.actionId)), /已绑定其他任务卡或版本/)
    assert.equal(after.attempts().length, 0)
    await after.workflow.confirm(after.action(action.taskId, 'intentional'))
    assert.equal(after.attempts()[0].taskId, action.taskId)
    assert.equal(after.snapshot().tasks.find((card) => card.id === other).status, 'held')
  } finally {
    after.close()
  }
})

test('重启保留挂起和已回传卡片，并继续未完成的同一次投递', async (t) => {
  const open = fixture(t)
  const before = open()
  let returned
  let held
  let interrupted
  let originalResult
  let oldAttempts
  try {
    returned = before.draft('保留已回传结果')
    await before.workflow.confirm(before.action(returned, 'complete'))
    originalResult = await waitForResult(before, returned)
    before.workflow.setSimulation({ projectId: before.projectId, state: 'unknown', chatId: before.testChatId })
    held = before.draft('仍由用户选择')
    interrupted = before.draft('重启期间执行')
    before.workflow.setSimulation({ projectId: before.projectId, state: 'idle' })
    await before.workflow.confirm(before.action(interrupted, 'resume'))
    assert.equal(before.snapshot().tasks.find((card) => card.id === interrupted).status, 'running')
    oldAttempts = before.attempts()
  } finally {
    before.close()
  }

  const after = open()
  try {
    after.workflow.restoreActiveDispatches()
    after.workflow.restoreActiveDispatches()
    await waitForResult(after, interrupted)
    const cards = after.snapshot().tasks
    assert.equal(cards.find((card) => card.id === held).status, 'held')
    assert.deepEqual(cards.find((card) => card.id === returned).result, originalResult)
    assert.deepEqual(after.attempts(), oldAttempts)
    assert.equal(after.db.prepare('SELECT count(*) AS count FROM task_results').get().count, 2)
    assert.equal(after.db.prepare('SELECT count(*) AS count FROM project_leases').get().count, 0)
    assert.deepEqual(after.db.prepare('PRAGMA foreign_key_check').all(), [])
  } finally {
    after.close()
  }
})
