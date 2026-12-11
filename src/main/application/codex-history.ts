import { realpath } from 'node:fs/promises'
import { isAbsolute } from 'node:path'
import type { CodexHistoryMessage, CodexMessagePage } from '../../shared/bridge'
import type { CodexChatBinding } from '../../shared/project'
import { CodexAppServer } from '../adapters/codex-app-server'
import { UserError } from './input'

async function connectBoundHistory(
  binding: CodexChatBinding,
  socketPath: string | undefined,
  clientVersion: string,
): Promise<CodexAppServer> {
  if (!socketPath || !isAbsolute(socketPath)) {
    throw new UserError('请用 DEVRELAY_CODEX_SOCKET 指定 Codex App Server 的绝对 socket 路径。')
  }
  const connection = await CodexAppServer.connect(socketPath, clientVersion)
  try {
    const directory = connection.codexHome && isAbsolute(connection.codexHome)
      ? await realpath(connection.codexHome) : null
    if (directory !== binding.storageDirectory) {
      throw new UserError('App Server 的 Codex 存储目录与角色绑定不一致。')
    }
    return connection
  } catch (error) {
    await closeHistory(connection)
    throw error
  }
}

function closeHistory(connection: CodexAppServer) {
  return connection.close().catch((error) => console.error('关闭 Codex 历史连接失败', error))
}

export async function watchCodexHistory(
  binding: CodexChatBinding,
  socketPath: string | undefined,
  clientVersion: string,
  signal: AbortSignal,
  onCompleted: () => void,
): Promise<void> {
  const connection = await connectBoundHistory(binding, socketPath, clientVersion)
  if (signal.aborted) {
    await closeHistory(connection)
    return
  }
  const stop = () => { void closeHistory(connection) }
  signal.addEventListener('abort', stop, { once: true })
  try {
    await connection.watchCompletedTurns(binding.threadId, onCompleted)
  } catch (error) {
    signal.removeEventListener('abort', stop)
    if (signal.aborted) return
    await closeHistory(connection)
    throw error
  }
}

export async function readCodexHistory(
  binding: CodexChatBinding,
  socketPath: string | undefined,
  clientVersion: string,
  cursor?: string,
): Promise<CodexMessagePage> {
  const connection = await connectBoundHistory(binding, socketPath, clientVersion)
  try {
    const page = await connection.readHistoryPage(binding.threadId, cursor)
    const messages: CodexHistoryMessage[] = []
    for (const turn of [...page.turns].reverse()) {
      for (const item of turn.items) {
        if (item.type === 'agentMessage' && typeof item.text === 'string' && item.text) {
          messages.push({ id: item.id, author: 'assistant', text: item.text })
        } else if (item.type === 'userMessage' && Array.isArray(item.content)) {
          const text = item.content.filter((part) => part?.type === 'text' && typeof part.text === 'string')
            .map((part) => part.text).join('\n')
          if (text) messages.push({ id: item.id, author: 'user', text })
        }
      }
    }
    return { messages, nextCursor: page.nextCursor }
  } finally {
    await closeHistory(connection)
  }
}
