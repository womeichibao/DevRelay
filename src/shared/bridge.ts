import type { NewRole, Project, ProjectSnapshot } from './project'

export interface DevRelayApi {
  listProjects(): Promise<Project[]>
  addProject(): Promise<Project | null>
  getProject(projectId: string): Promise<ProjectSnapshot>
  addRole(input: NewRole): Promise<void>
}

export type Reply<T> = { ok: true; value: T } | { ok: false; message: string }
