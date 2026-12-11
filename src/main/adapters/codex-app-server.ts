import { on, once } from 'node:events'
import { Socket } from 'node:net'
import { isAbsolute } from 'node:path'
import WebSocket, { type RawData } from 'ws'

const handshakeTimeout = 5000
const initializeId = 1
const historyPageSize = 20

interface Closure {
  code: number
  receivedEof: boolean
}

interface HistoryTurn {
  id: string
  items: Array<{ id: string; type: string; [field: string]: unknown }>
}

export interface CodexHistoryPage {
  threadId: string
  turns: HistoryTurn[]
  nextCursor: string | null
}

function send(socket: WebSocket, message: object): Promise<void> {
  return new Promise((resolve, reject) => {
    socket.send(JSON.stringify(message), (error) => {
      if (error) reject(error)
      else resolve()
    })
  })
}

async function request<T>(socket: WebSocket, id: number, method: string, params: object): Promise<T> {
  const messages = on(socket, 'message', {
    signal: AbortSignal.timeout(handshakeTimeout),
    close: ['close'],
  })

  try {
    await send(socket, { id, method, params })
    for await (const [data] of messages) {
      const reply = JSON.parse(data.toString())
      if (reply?.id !== id || reply.method !== undefined) continue
      if (reply.error) throw new Error(`Codex ${method} 失败：${reply.error.message}`)
      if (!('result' in reply)) throw new Error(`Codex ${method} 回执缺少结果。`)
      return reply.result as T
    }
    throw new Error(`Codex App Server 在 ${method} 完成前关闭了连接。`)
  } catch (error) {
    if (error instanceof Error && error.name === 'AbortError') {
      throw new Error(`等待 Codex ${method} 回执超时。`, { cause: error })
    }
    throw error
  } finally {
    await messages.return?.()
  }
}

export class CodexAppServer {
  private nextRequestId = initializeId + 1
  private closing?: Promise<number>

  private constructor(
    private readonly socket: WebSocket,
    private readonly closed: Promise<Closure>,
    readonly userAgent: string,
    readonly codexHome: string | null,
  ) {}

  static async connect(socketPath: string, clientVersion: string): Promise<CodexAppServer> {
    if (!isAbsolute(socketPath)) throw new Error('Codex App Server 需要绝对 Unix socket 路径。')
    const transport = new Socket()
    const socket = new WebSocket('ws://localhost/', {
      createConnection: () => transport.connect(socketPath),
      handshakeTimeout,
    })
    const closed = new Promise<Closure>((resolve) => {
      socket.once('close', (code) => resolve({ code, receivedEof: transport.readableEnded }))
    })
    // 握手后发生的传输错误以关闭码反映给调用方。
    socket.on('error', () => {})

    try {
      await once(socket, 'open')
      const result = await request<{ userAgent?: string; codexHome?: string }>(socket, initializeId, 'initialize', {
        clientInfo: { name: 'devrelay', version: clientVersion },
      })
      const userAgent = result?.userAgent
      if (typeof userAgent !== 'string' || !userAgent) {
        throw new Error('Codex initialize 回执缺少 userAgent。')
      }
      await send(socket, { method: 'initialized' })
      const codexHome = typeof result.codexHome === 'string' ? result.codexHome : null
      return new CodexAppServer(socket, closed, userAgent, codexHome)
    } catch (error) {
      socket.terminate()
      await closed
      throw error
    }
  }

  async readHistoryPage(threadId: string, cursor?: string): Promise<CodexHistoryPage> {
    const result = await request<{ thread: { id: string } }>(
      this.socket, this.nextRequestId++, 'thread/read', { threadId, includeTurns: false },
    )
    if (result?.thread?.id !== threadId) throw new Error('Codex 返回的会话 ID 与请求不一致。')

    const page = await request<{ data: HistoryTurn[]; nextCursor?: string | null }>(
      this.socket, this.nextRequestId++, 'thread/turns/list', {
        threadId, cursor, limit: historyPageSize, sortDirection: 'desc', itemsView: 'full',
      },
    )
    if (!Array.isArray(page?.data)) throw new Error('Codex 历史回执缺少轮次列表。')
    return { threadId: result.thread.id, turns: page.data, nextCursor: page.nextCursor ?? null }
  }

  async startReadOnlyTurn(threadId: string, text: string): Promise<string> {
    const result = await request<{ turn: { id: string } }>(this.socket, this.nextRequestId++, 'turn/start', {
      threadId,
      input: [{ type: 'text', text }],
      sandboxPolicy: { type: 'readOnly', networkAccess: false },
      approvalPolicy: 'never',
    })
    const turnId = result?.turn?.id
    if (typeof turnId !== 'string' || !turnId) throw new Error('Codex turn/start 回执缺少原生轮次 ID。')
    return turnId
  }

  async watchCompletedTurns(threadId: string, completed: () => void): Promise<void> {
    const onMessage = (data: RawData) => {
      let message
      try {
        message = JSON.parse(data.toString())
      } catch {
        return
      }
      if (message?.method === 'turn/completed' && message.params?.threadId === threadId) completed()
    }
    this.socket.on('message', onMessage)
    try {
      const result = await request<{ thread: { id: string } }>(
        this.socket, this.nextRequestId++, 'thread/resume', { threadId, excludeTurns: true },
      )
      if (result?.thread?.id !== threadId) throw new Error('Codex 返回的会话 ID 与订阅目标不一致。')
    } catch (error) {
      this.socket.off('message', onMessage)
      throw error
    }
  }

  close(): Promise<number> {
    if (this.closing) return this.closing
    const initiated = this.socket.readyState === WebSocket.OPEN
    this.socket.close(1000)
    this.closing = this.closed.then(({ code, receivedEof }) => {
      // Codex 0.176.0 在收到关闭帧后直接结束 Unix socket。
      if (code === 1000 || (initiated && code === 1006 && receivedEof)) return code
      throw new Error(`Codex App Server 连接异常关闭（${code}）。`)
    })
    return this.closing
  }
}
