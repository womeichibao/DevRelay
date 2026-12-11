import { app, BrowserWindow, dialog, ipcMain, type IpcMainInvokeEvent } from 'electron'
import { pathToFileURL } from 'node:url'
import type { Reply } from '../shared/bridge'
import type { TaskRef } from '../shared/task'
import { readCodexHistory, watchCodexHistory } from './application/codex-history'
import { fields, requiredText, revisionNumber, UserError } from './application/input'
import type { TaskWorkflow } from './application/task-workflow'
import type { Projects } from './storage/projects'
import { readVersion, resolveWorkspace } from './workspace/git'

function taskRef(request: Record<string, unknown>): TaskRef {
  return {
    projectId: requiredText(request.projectId, '项目', 100),
    taskId: requiredText(request.taskId, '任务卡', 100),
    revision: revisionNumber(request.revision),
  }
}

export function registerIpc(
  documentPath: string,
  projects: Projects,
  workflow: TaskWorkflow,
  getWindow: () => BrowserWindow | null,
) {
  const trustedUrl = pathToFileURL(documentPath).href
  let historyWatch: { id: string; controller: AbortController } | undefined

  function boundChat(request: Record<string, unknown>) {
    const projectId = requiredText(request.projectId, '项目', 100)
    const chatId = requiredText(request.chatId, '角色聊天', 100)
    const role = projects.roles(projectId).find((candidate) => candidate.chatId === chatId)
    if (!role?.codexThreadId || !role.codexStorageNamespace) {
      throw new UserError('该角色尚未绑定 Codex 会话。')
    }
    return { threadId: role.codexThreadId, storageDirectory: role.codexStorageNamespace }
  }

  function stopHistoryWatch(id: string) {
    if (historyWatch?.id !== id) return
    historyWatch.controller.abort()
    historyWatch = undefined
  }

  function handle<T>(channel: string, run: (input: unknown, window: BrowserWindow) => T | Promise<T>) {
    ipcMain.handle(channel, async (event: IpcMainInvokeEvent, input: unknown): Promise<Reply<T>> => {
      const window = getWindow()
      const frame = event.senderFrame
      if (!window || event.sender !== window.webContents || frame !== event.sender.mainFrame || frame.url !== trustedUrl) {
        return { ok: false, message: '此页面无法调用工作台接口。' }
      }

      try {
        return { ok: true, value: await run(input, window) }
      } catch (error) {
        if (error instanceof UserError) return { ok: false, message: error.message }
        console.error(channel, error)
        return { ok: false, message: '操作失败，请重试。' }
      }
    })
  }

  handle('project:list', () => projects.list())
  handle('project:add', async (_input, window) => {
    const selection = await dialog.showOpenDialog(window, {
      title: '选择 Git 工作目录',
      buttonLabel: '添加项目',
      properties: ['openDirectory'],
    })
    const [directory] = selection.filePaths
    if (selection.canceled || !directory) return null
    return projects.add(await resolveWorkspace(directory))
  })
  handle('project:snapshot', async (input) => {
    const project = projects.get(requiredText(input, '项目', 100))
    const version = await readVersion(project.directory)
    return { project, roles: projects.roles(project.id), version, ...workflow.snapshot(project.id) }
  })
  handle('role:add', (input) => {
    const request = fields(input)
    projects.addRole({
      projectId: requiredText(request.projectId, '项目', 100),
      name: requiredText(request.name, '角色名称', 40),
      description: requiredText(request.description, '职责描述', 500),
    })
  })
  handle('chat:bind-codex', (input) => {
    const request = fields(input)
    const projectId = requiredText(request.projectId, '项目', 100)
    const chatId = requiredText(request.chatId, '角色聊天', 100)
    projects.bindCodexChat(projectId, chatId, {
      storageDirectory: requiredText(request.storageDirectory, 'Codex 存储目录', 4096),
      threadId: requiredText(request.threadId, '原生会话 ID', 100),
    })
  })
  handle('chat:codex-history', (input) => {
    const request = fields(input)
    const cursor = request.cursor
    if (cursor !== undefined && (typeof cursor !== 'string' || cursor.length === 0)) {
      throw new UserError('聊天历史游标有误。')
    }
    return readCodexHistory(boundChat(request), process.env.DEVRELAY_CODEX_SOCKET, app.getVersion(), cursor)
  })
  handle('chat:watch-codex-history', async (input, window) => {
    const request = fields(input)
    const binding = boundChat(request)
    const id = requiredText(request.watchId, '会话订阅', 100)
    historyWatch?.controller.abort()
    const controller = new AbortController()
    historyWatch = { id, controller }
    const closeWindow = () => stopHistoryWatch(id)
    window.once('closed', closeWindow)
    controller.signal.addEventListener('abort', () => window.off('closed', closeWindow), { once: true })
    try {
      await watchCodexHistory(binding, process.env.DEVRELAY_CODEX_SOCKET, app.getVersion(), controller.signal, () => {
        if (!controller.signal.aborted && !window.isDestroyed()) window.webContents.send('chat:codex-history-changed', id)
      })
    } catch (error) {
      stopHistoryWatch(id)
      throw error
    }
  })
  handle('chat:stop-codex-history', (input) => {
    stopHistoryWatch(requiredText(input, '会话订阅', 100))
  })

  handle('simulation:set', (input) => {
    const request = fields(input)
    const projectId = requiredText(request.projectId, '项目', 100)
    const state = request.state
    if (state === 'idle') return workflow.setSimulation({ projectId, state })
    if (state !== 'busy' && state !== 'waiting' && state !== 'unknown') {
      throw new UserError('请选择模拟状态。')
    }
    workflow.setSimulation({ projectId, state, chatId: requiredText(request.chatId, '占用聊天', 100) })
  })
  handle('task:save-draft', (input) => {
    const request = fields(input)
    const previous = request.previous === undefined ? undefined : fields(request.previous)
    return workflow.saveDraft({
      projectId: requiredText(request.projectId, '项目', 100),
      sourceChatId: requiredText(request.sourceChatId, '来源聊天', 100),
      targetChatId: requiredText(request.targetChatId, '接收聊天', 100),
      title: requiredText(request.title, '任务标题', 90),
      instructions: requiredText(request.instructions, '任务口令', 4000),
      acceptance: requiredText(request.acceptance, '验收条件', 2000),
      previous: previous && {
        taskId: requiredText(previous.taskId, '任务卡', 100),
        revision: revisionNumber(previous.revision),
      },
    })
  })
  handle('task:hold', (input) => workflow.hold(taskRef(fields(input))))
  handle('task:cancel', (input) => workflow.cancel(taskRef(fields(input))))
  handle('task:confirm', (input) => {
    const request = fields(input)
    return workflow.confirm({
      ...taskRef(request),
      actionId: requiredText(request.actionId, '确认操作标识', 100),
    })
  })
}
