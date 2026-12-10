import assert from 'node:assert/strict'
import { withLab } from './lab.mjs'

await withLab(async ({ workspace, connect, git }) => {
  const first = await connect('first')
  const { thread } = await first.request('thread/start', {
    cwd: workspace,
    ephemeral: true,
    sandbox: 'read-only',
    approvalPolicy: 'never',
  })
  const observer = await connect('observer')
  const listed = await observer.request('thread/loaded/list', {})
  assert(listed.data.includes(thread.id), '另一个连接应能看到同宿主的已加载会话')
  const { thread: observed } = await observer.request('thread/read', { threadId: thread.id })
  assert.equal(observed.id, thread.id)
  assert.equal(await git('status', '--porcelain'), '')
  console.log(`同宿主握手、临时会话和跨连接查询通过：${thread.id}（${observed.status.type}）`)
})
