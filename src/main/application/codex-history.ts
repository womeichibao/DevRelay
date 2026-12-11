import { realpath } from 'node:fs/promises'
import { isAbsolute } from 'node:path'
import type { CodexHistoryMessage } from '../../shared/bridge'
import type { CodexChatBinding } from '../../shared/project'
import { CodexAppServer } from '../adapters/codex-app-server'
import { UserError } from './input'

export async function readCodexHistory(
  binding: CodexChatBinding,
  socketPath: string | undefined,
  clientVersion: string,
): Promise<CodexHistoryMessage[]> {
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
    const page = await connection.readHistoryPage(binding.threadId)
    const messages: CodexHistoryMessage[] = []
    for (const turn of [...page.turns].reverse()) {
      for (const item of turn.items) {
        if (item.type === 'agentMessage' && typeof item.text === 'string' && item.text) {
          messages.push({ author: 'assistant', text: item.text })
        } else if (item.type === 'userMessage' && Array.isArray(item.content)) {
          const text = item.content.filter((part) => part?.type === 'text' && typeof part.text === 'string')
            .map((part) => part.text).join('\n')
          if (text) messages.push({ author: 'user', text })
        }
      }
    }
    return messages
  } finally {
    await connection.close().catch((error) => console.error('关闭 Codex 历史连接失败', error))
  }
}
