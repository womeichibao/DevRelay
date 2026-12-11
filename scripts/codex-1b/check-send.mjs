import assert from 'node:assert/strict'
import { writeFile } from 'node:fs/promises'
import { join } from 'node:path'
import { createInterface } from 'node:readline/promises'
import { stdin, stdout } from 'node:process'
import { CodexAppServer } from '../../dist/main/main/adapters/codex-app-server.js'
import devRelay from '../../package.json' with { type: 'json' }
import { withLab } from './lab.mjs'

async function promptForTestMessage() {
  if (!stdin.isTTY) throw new Error('请在交互式终端手动触发发送验证。')
  const terminal = createInterface({ input: stdin, output: stdout })
  try {
    const text = await terminal.question('输入一条发送到专用只读会话的短文本（回车发送，留空取消）：')
    if (text.length > 120) throw new Error('测试文本最多 120 个字符。')
    return text.trim() ? text : null
  } finally {
    terminal.close()
  }
}

const text = await promptForTestMessage()
if (text !== null) {
  await withLab(async ({ directory, workspace, endpoint, connect, git }) => {
    const observer = await connect('send-fixture')
    const { thread } = await observer.request('thread/start', {
      cwd: workspace,
      ephemeral: false,
      sandbox: 'read-only',
      approvalPolicy: 'never',
    })
    const connection = await CodexAppServer.connect(endpoint.slice('unix://'.length), devRelay.version)
    try {
      const turnId = await connection.startReadOnlyTurn(thread.id, text)
      console.log(`收到原生轮次回执 ${turnId}`)
      await observer.event('turn/completed', (event) =>
        event.threadId === thread.id && event.turn.id === turnId, 60_000)

      const page = await connection.readHistoryPage(thread.id)
      assert.equal(page.threadId, thread.id)
      assert.deepEqual(page.turns.map((turn) => turn.id), [turnId], '专用会话应只记录一个原生轮次')
      const userMessages = page.turns[0].items.filter((item) => item.type === 'userMessage')
      assert.equal(userMessages.length, 1)
      assert.equal(userMessages[0].content.filter((part) => part.type === 'text')
        .map((part) => part.text).join('\n'), text)
      assert.equal(git('status', '--porcelain'), '')

      await writeFile(join(directory, 'single-send.json'), JSON.stringify({ threadId: thread.id, turnId, text }, null, 2),
        { mode: 0o600 })
      console.log(`已按原会话 ID ${page.threadId} 回读同一条消息，历史中只有一个轮次`)
    } finally {
      await connection.close()
    }
  })
} else {
  console.log('已取消发送验证。')
}
