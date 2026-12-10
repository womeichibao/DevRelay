import { execFile } from 'node:child_process'
import { realpath } from 'node:fs/promises'
import { promisify } from 'node:util'
import type { WorkspaceVersion } from '../../shared/project'
import { UserError } from '../application/input'

const execute = promisify(execFile)

async function git(directory: string, ...args: string[]) {
  const { stdout } = await execute('git', ['-C', directory, ...args], { timeout: 3000 })
  return stdout.replace(/\n$/, '')
}

export async function resolveWorkspace(directory: string): Promise<string> {
  try {
    return await realpath(await git(directory, 'rev-parse', '--show-toplevel'))
  } catch {
    throw new UserError('请选择本地 Git 工作目录。')
  }
}

export async function readVersion(directory: string): Promise<WorkspaceVersion | null> {
  try {
    const branch = await git(directory, 'branch', '--show-current')
    const head = await git(directory, 'rev-parse', '--verify', 'HEAD').catch(() => null)
    return { branch: branch || null, head }
  } catch {
    return null
  }
}
