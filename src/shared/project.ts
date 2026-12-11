import type { RoleKind } from './roles'
import type { ProjectActivity, TaskCard } from './task'

export interface Project {
  id: string
  name: string
  directory: string
}

export interface Role {
  id: string
  kind: RoleKind
  name: string
  description: string
  readOnly: boolean
  chatId: string
  codexThreadId: string | null
  codexStorageNamespace: string | null
}

export interface CodexChatBinding {
  storageDirectory: string
  threadId: string
}

export interface SaveCodexChatBinding extends CodexChatBinding {
  projectId: string
  chatId: string
}

export interface WorkspaceVersion {
  branch: string | null
  head: string | null
}

export interface ProjectSnapshot {
  project: Project
  roles: Role[]
  version: WorkspaceVersion | null
  activity: ProjectActivity
  simulation: ProjectActivity
  tasks: TaskCard[]
}

export interface NewRole {
  projectId: string
  name: string
  description: string
}
