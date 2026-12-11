import assert from 'node:assert/strict'
import { CodexAppServer } from '../../dist/main/main/adapters/codex-app-server.js'
import devRelay from '../../package.json' with { type: 'json' }
import { withLab } from './lab.mjs'

await withLab(async ({ endpoint }) => {
  const connection = await CodexAppServer.connect(endpoint.slice('unix://'.length), devRelay.version)
  try {
    assert.match(connection.userAgent, /\bdevrelay\b/i)
    console.log('主进程适配器收到 initialize 回执并发送 initialized')
  } finally {
    const code = await connection.close()
    console.log(`主动关闭已完成，WebSocket 关闭码 ${code}`)
  }
})
