import assert from 'node:assert/strict'
import { execFileSync, spawn } from 'node:child_process'
import { createWriteStream, existsSync, writeFileSync } from 'node:fs'
import { mkdtemp, mkdir, realpath, writeFile } from 'node:fs/promises'
import { join } from 'node:path'
import { setTimeout as sleep } from 'node:timers/promises'
import { once } from 'node:events'
import WebSocket from 'ws'

export const binary = process.env.DEVRELAY_CODEX_BIN || 'codex'

export async function waitFor(check, label, timeout = 15_000) {
  const deadline = Date.now() + timeout
  do {
    const result = await check()
    if (result) return result
    await sleep(80)
  } while (Date.now() < deadline)
  throw new Error(`等待超时：${label}`)
}

class Client {
  nextId = 1
  pending = new Map()
  messages = []

  constructor(socket, name, log) {
    this.socket = socket
    this.name = name
    this.log = log
    socket.on('message', (raw) => {
      const message = JSON.parse(raw.toString())
      this.log('receive', message)
      if (message.method) {
        this.messages.push(message)
        return
      }
      const pending = this.pending.get(message.id)
      if (!pending) return
      this.pending.delete(message.id)
      if (message.error) pending.reject(new Error(`${pending.method}：${message.error.message}`))
      else pending.resolve(message.result)
    })
    socket.on('error', () => {})
    socket.on('close', () => {
      for (const pending of this.pending.values()) pending.reject(new Error('App Server 连接已关闭'))
      this.pending.clear()
    })
  }

  send(message) {
    this.log('send', message)
    this.socket.send(JSON.stringify(message))
  }

  async request(method, params, timeout = 15_000) {
    const id = this.nextId++
    let timer
    try {
      return await new Promise((resolve, reject) => {
        timer = setTimeout(() => reject(new Error(`RPC 超时：${method}`)), timeout)
        this.pending.set(id, { resolve, reject, method })
        this.send({ id, method, params })
      })
    } finally {
      clearTimeout(timer)
      this.pending.delete(id)
    }
  }

  respond(id, result) {
    this.send({ id, result })
  }

  event(method, where = () => true, timeout = 15_000) {
    return waitFor(() => this.messages.find((message) => message.method === method && where(message.params)), method, timeout)
  }

  close() {
    this.socket.terminate()
  }
}

export async function withLab(run, { serve = true } = {}) {
  const directory = await realpath(await mkdtemp('/tmp/devrelay-1b.'))
  const workspace = join(directory, 'project')
  const socketPath = join(directory, 'codex.sock')
  const endpoint = `unix://${socketPath}`
  const stderr = createWriteStream(join(directory, 'server.stderr.log'), { mode: 0o600 })
  const clients = new Set()
  let server
  let ended

  try {
    await mkdir(workspace)
    await writeFile(join(workspace, 'fixture.txt'), 'DevRelay 1B fixture\n')
    const git = (...args) => execFileSync('git', ['-C', workspace, ...args], { encoding: 'utf8' }).trim()
    git('init', '-q', '-b', 'main')
    git('add', 'fixture.txt')
    git('-c', 'user.name=DevRelay test', '-c', 'user.email=devrelay@example.invalid', '-c', 'core.hooksPath=/dev/null',
      'commit', '-qm', 'test: 添加专用样本')
    const version = execFileSync(binary, ['--version'], { encoding: 'utf8' }).trim()
    writeFileSync(join(directory, 'environment.json'), JSON.stringify({
      version, platform: process.platform, architecture: process.arch, workspace, endpoint, head: git('rev-parse', 'HEAD'),
    }, null, 2) + '\n', { mode: 0o600 })
    console.log(`证据目录 ${directory}`)
    console.log(`Codex ${version}，接入 ${endpoint}`)

    if (serve) {
      server = spawn(binary, ['app-server', '--listen', endpoint], { cwd: workspace, stdio: ['ignore', 'pipe', 'pipe'] })
      server.stdout.resume()
      server.stderr.pipe(stderr, { end: false })
      ended = once(server, 'exit')
      // 如果可执行文件启动失败，下面的就绪检查会报告具体原因。
      void ended.catch(() => {})
      let failure
      server.on('error', (error) => { failure = error })
      await waitFor(() => {
        if (failure) throw failure
        if (server.exitCode !== null || server.signalCode !== null) {
          throw new Error(`App Server 已退出，请查看 ${stderr.path}`)
        }
        return existsSync(socketPath)
      }, '专用 Unix socket 就绪')
    }

    async function connect(name) {
      assert.match(name, /^[a-z0-9-]+$/)
      const socket = new WebSocket(`ws+unix://${socketPath}:/`, { handshakeTimeout: 5000 })
      await once(socket, 'open')
      const file = join(directory, `${name}.jsonl`)
      const client = new Client(socket, name, (direction, message) => writeFileSync(file,
        JSON.stringify({ at: new Date().toISOString(), direction, ...message }) + '\n', { flag: 'a', mode: 0o600 }))
      clients.add(client)
      await client.request('initialize', {
        clientInfo: { name: `devrelay-lab-${name}`, version: '1.0.0' },
        capabilities: { experimentalApi: true },
      })
      client.send({ method: 'initialized' })
      return client
    }

    return await run({ directory, workspace, endpoint, connect, git })
  } finally {
    for (const client of clients) client.close()
    if (server?.pid && server.exitCode === null && server.signalCode === null) {
      server.kill()
      const stopped = await Promise.race([ended.then(() => true), sleep(2000, false, { ref: false })])
      if (!stopped) {
        server.kill('SIGKILL')
        await ended
      }
    }
    stderr.end()
  }
}
