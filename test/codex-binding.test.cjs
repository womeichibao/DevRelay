const assert = require('node:assert/strict')
const { mkdtempSync, mkdirSync, realpathSync, rmSync, symlinkSync } = require('node:fs')
const os = require('node:os')
const path = require('node:path')
const { test } = require('node:test')
const { openDatabase } = require('../dist/main/main/storage/database.js')
const { Projects } = require('../dist/main/main/storage/projects.js')

function fixture(t) {
  const directory = mkdtempSync(path.join(os.tmpdir(), 'devrelay-codex-binding-'))
  t.after(() => rmSync(directory, { recursive: true, force: true }))
  return { directory, databasePath: path.join(directory, 'devrelay.sqlite') }
}

test('按 Codex 存储目录和原生 ID 唯一绑定，重开数据库后可读回', (t) => {
  const { directory, databasePath } = fixture(t)
  const storageDirectory = path.join(directory, 'sessions')
  const otherStorage = path.join(directory, 'other-sessions')
  const storageAlias = path.join(directory, 'sessions-alias')
  mkdirSync(storageDirectory)
  mkdirSync(otherStorage)
  symlinkSync(storageDirectory, storageAlias, 'dir')

  const db = openDatabase(databasePath)
  const projects = new Projects(db)
  const first = projects.add(path.join(directory, 'first'))
  const second = projects.add(path.join(directory, 'second'))
  const [role, teammate] = projects.roles(first.id)
  const [otherRole] = projects.roles(second.id)
  const binding = { storageDirectory, threadId: 'native-id' }

  try {
    projects.bindCodexChat(first.id, role.chatId, { ...binding, threadId: ' native-id ' })
    projects.bindCodexChat(first.id, role.chatId, binding)
    assert.throws(() => projects.bindCodexChat(first.id, teammate.chatId, binding), /已绑定到其他角色/)
    assert.throws(() => projects.bindCodexChat(second.id, otherRole.chatId, {
      ...binding,
      storageDirectory: storageAlias,
    }), /已绑定到其他角色/)
    assert.throws(() => projects.bindCodexChat(second.id, role.chatId, binding), /聊天不属于该项目/)
    projects.bindCodexChat(second.id, otherRole.chatId, { ...binding, storageDirectory: otherStorage })
  } finally {
    db.close()
  }

  const reopened = openDatabase(databasePath)
  try {
    const restored = new Projects(reopened)
    assert.deepEqual(restored.roles(first.id)[0], {
      ...role,
      codexThreadId: 'native-id',
      codexStorageNamespace: realpathSync.native(storageDirectory),
    })
    assert.equal(restored.roles(first.id)[1].codexThreadId, null)
    assert.equal(restored.roles(second.id)[0].codexStorageNamespace, realpathSync.native(otherStorage))
    restored.bindCodexChat(first.id, role.chatId, null)
    assert.deepEqual(restored.roles(first.id)[0], role)
    restored.bindCodexChat(first.id, teammate.chatId, binding)
    assert.equal(restored.roles(first.id)[1].codexThreadId, 'native-id')
  } finally {
    reopened.close()
  }
})

test('版本 3 数据库升级后保留已有角色和聊天', (t) => {
  const { directory, databasePath } = fixture(t)
  const db = openDatabase(databasePath)
  const projects = new Projects(db)
  const project = projects.add(directory)
  const originalRoles = projects.roles(project.id)
  try {
    db.exec(`
      DROP INDEX chats_codex_session;
      ALTER TABLE chats DROP COLUMN codex_thread_id;
      ALTER TABLE chats DROP COLUMN codex_storage_namespace;
      PRAGMA user_version = 3;
    `)
  } finally {
    db.close()
  }

  const upgraded = openDatabase(databasePath)
  try {
    const restored = new Projects(upgraded)
    assert.deepEqual(restored.roles(project.id), originalRoles)
    assert.throws(() => restored.bindCodexChat(project.id, originalRoles[0].chatId, {
      storageDirectory: directory,
      threadId: ' ',
    }), /请填写 Codex 原生会话 ID/)
    restored.bindCodexChat(project.id, originalRoles[0].chatId, { storageDirectory: directory, threadId: 'existing' })
    assert.equal(restored.roles(project.id)[0].codexThreadId, 'existing')
  } finally {
    upgraded.close()
  }
})
