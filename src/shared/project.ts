import type { RoleKind } from './roles'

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
}

export interface WorkspaceVersion {
  branch: string | null
  head: string | null
}

export interface ProjectSnapshot {
  project: Project
  roles: Role[]
  version: WorkspaceVersion | null
}

export interface NewRole {
  projectId: string
  name: string
  description: string
}
