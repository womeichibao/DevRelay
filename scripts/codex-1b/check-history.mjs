import assert from 'node:assert/strict'
import { randomUUID } from 'node:crypto'
import { CodexAppServer } from '../../dist/main/main/adapters/codex-app-server.js'
import devRelay from '../../package.json' with { type: 'json' }
import { withLab } from './lab.mjs'

await withLab(async ({ workspace, endpoint, connect }) => {
  const writer = await connect('history-fixture')
  const { thread } = await writer.request('thread/start', {
    cwd: workspace,
    ephemeral: false,
    sandbox: 'read-only',
    approvalPolicy: 'never',
  })
  const knownMessage = `Reply only with OK. DevRelay history fixture: ${randomUUID()}`
  const { turn } = await writer.request('turn/start', {
    threadId: thread.id,
    input: [{ type: 'text', text: knownMessage }],
  })
  await writer.event('turn/completed', (event) =>
    event.threadId === thread.id && event.turn.id === turn.id, 60_000)

  const reader = await CodexAppServer.connect(endpoint.slice('unix://'.length), devRelay.version)
  try {
    const page = await reader.readHistoryPage(thread.id)
    assert.equal(page.threadId, thread.id)
    assert(page.turns.some((entry) => entry.items.some((item) => item.type === 'userMessage'
      && item.content.some((part) => part.type === 'text' && part.text === knownMessage))),
    '首屏历史应包含事先写入的完整用户消息')
    console.log(`历史验证通过，会话 ID ${page.threadId}，已读回已知消息`)
  } finally {
    await reader.close()
  }
})
