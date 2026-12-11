import { randomUUID } from 'node:crypto'
import { realpathSync, statSync } from 'node:fs'
import path from 'node:path'
import type { DatabaseSync } from 'node:sqlite'
import type { CodexChatBinding, NewRole, Project, Role } from '../../shared/project'
import { builtInRoles, type RoleKind } from '../../shared/roles'
import { UserError } from '../application/input'
import { inTransaction } from './database'

type RoleRow = Omit<Role, 'readOnly'> & { readOnly: number }
const SQLITE_CONSTRAINT_UNIQUE = 2067

function codexStorageNamespace(directory: string): string {
  const invalidDirectory = '请选择有效的 Codex 会话存储目录。'
  if (!path.isAbsolute(directory)) throw new UserError(invalidDirectory)
  try {
    const canonicalDirectory = realpathSync.native(directory)
    if (statSync(canonicalDirectory).isDirectory()) return canonicalDirectory
  } catch {
    throw new UserError(invalidDirectory)
  }
  throw new UserError(invalidDirectory)
}

export class Projects {
  constructor(private readonly db: DatabaseSync) {}

  list(): Project[] {
    return this.db.prepare('SELECT id, name, directory FROM projects ORDER BY rowid').all() as unknown as Project[]
  }

  get(projectId: string): Project {
    const project = this.db.prepare('SELECT id, name, directory FROM projects WHERE id = ?')
      .get(projectId) as unknown as Project | undefined
    if (!project) throw new UserError('项目不存在。')
    return project
  }

  add(directory: string): Project {
    return inTransaction(this.db, () => {
      const existing = this.db.prepare('SELECT id, name, directory FROM projects WHERE directory = ?')
        .get(directory) as unknown as Project | undefined
      if (existing) return existing

      const project = { id: randomUUID(), name: path.basename(directory) || directory, directory }
      this.db.prepare('INSERT INTO projects (id, name, directory) VALUES (?, ?, ?)')
        .run(project.id, project.name, directory)
      for (const role of builtInRoles) {
        this.insertRole(project.id, role.kind, role.name, role.description)
      }
      return project
    })
  }

  roles(projectId: string): Role[] {
    const rows = this.db.prepare(`
      SELECT roles.id, kind, name, description, read_only AS readOnly, chats.id AS chatId,
             chats.codex_thread_id AS codexThreadId, chats.codex_storage_namespace AS codexStorageNamespace
      FROM roles JOIN chats ON chats.role_id = roles.id
      WHERE roles.project_id = ? ORDER BY roles.rowid
    `).all(projectId) as unknown as RoleRow[]
    return rows.map((row) => ({ ...row, readOnly: row.readOnly === 1 }))
  }

  bindCodexChat(projectId: string, chatId: string, binding: CodexChatBinding | null): void {
    const threadId = binding?.threadId.trim() ?? null
    if (threadId === '') throw new UserError('请填写 Codex 原生会话 ID。')
    const namespace = binding ? codexStorageNamespace(binding.storageDirectory) : null
    try {
      const result = this.db.prepare(`
        UPDATE chats SET codex_storage_namespace = ?, codex_thread_id = ?
        WHERE project_id = ? AND id = ?
      `).run(namespace, threadId, projectId, chatId)
      if (!result.changes) throw new UserError('聊天不属于该项目。')
    } catch (error) {
      if (error instanceof Error && 'errcode' in error && error.errcode === SQLITE_CONSTRAINT_UNIQUE) {
        throw new UserError('该 Codex 会话已绑定到其他角色。')
      }
      throw error
    }
  }

  addRole(input: NewRole): void {
    inTransaction(this.db, () => {
      this.get(input.projectId)
      if (this.db.prepare('SELECT 1 FROM roles WHERE project_id = ? AND name = ?').get(input.projectId, input.name)) {
        throw new UserError('该项目已有同名角色。')
      }
      this.insertRole(input.projectId, 'custom', input.name, input.description)
    })
  }

  private insertRole(projectId: string, kind: RoleKind, name: string, description: string) {
    const roleId = randomUUID()
    this.db.prepare('INSERT INTO roles (id, project_id, kind, name, description, read_only) VALUES (?, ?, ?, ?, ?, ?)')
      .run(roleId, projectId, kind, name, description, Number(kind === 'custom'))
    this.db.prepare('INSERT INTO chats (id, project_id, role_id) VALUES (?, ?, ?)')
      .run(randomUUID(), projectId, roleId)
  }
}
