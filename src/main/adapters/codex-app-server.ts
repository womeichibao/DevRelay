import { on, once } from 'node:events'
import { Socket } from 'node:net'
import { isAbsolute } from 'node:path'
import WebSocket from 'ws'

const handshakeTimeout = 5000

interface Closure {
  code: number
  receivedEof: boolean
}

async function initialize(socket: WebSocket, clientVersion: string): Promise<string> {
  const id = 1
  const messages = on(socket, 'message', {
    signal: AbortSignal.timeout(handshakeTimeout),
    close: ['close'],
  })

  try {
    socket.send(JSON.stringify({
      id,
      method: 'initialize',
      params: { clientInfo: { name: 'devrelay', version: clientVersion } },
    }))

    for await (const [data] of messages) {
      const reply = JSON.parse(data.toString())
      if (reply.id !== id || reply.method !== undefined) continue
      if (reply.error) throw new Error(`Codex initialize 失败：${reply.error.message}`)
      const userAgent = reply.result?.userAgent
      if (typeof userAgent !== 'string' || !userAgent) {
        throw new Error('Codex initialize 回执缺少 userAgent。')
      }

      await new Promise<void>((resolve, reject) => {
        socket.send(JSON.stringify({ method: 'initialized' }), (error) => {
          if (error) reject(error)
          else resolve()
        })
      })
      return userAgent
    }
    throw new Error('Codex App Server 在 initialize 完成前关闭了连接。')
  } finally {
    await messages.return?.()
  }
}

export class CodexAppServer {
  private closing?: Promise<number>

  private constructor(
    private readonly socket: WebSocket,
    private readonly closed: Promise<Closure>,
    readonly userAgent: string,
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
      const userAgent = await initialize(socket, clientVersion)
      return new CodexAppServer(socket, closed, userAgent)
    } catch (error) {
      socket.terminate()
      await closed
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
