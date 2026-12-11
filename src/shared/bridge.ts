import type { NewRole, Project, ProjectSnapshot, SaveCodexChatBinding } from './project'
import type { DispatchConfirmation, SimulationInput, TaskDraft, TaskRef } from './task'

export interface DevRelayApi {
  listProjects(): Promise<Project[]>
  addProject(): Promise<Project | null>
  getProject(projectId: string): Promise<ProjectSnapshot>
  addRole(input: NewRole): Promise<void>
  bindCodexChat(input: SaveCodexChatBinding): Promise<void>
  readCodexHistory(projectId: string, chatId: string, cursor?: string): Promise<CodexMessagePage>
  watchCodexHistory(projectId: string, chatId: string, watchId: string): Promise<void>
  stopWatchingCodexHistory(watchId: string): Promise<void>
  onCodexHistoryChanged(listener: (watchId: string) => void): () => void
  setSimulation(input: SimulationInput): Promise<void>
  saveDraft(input: TaskDraft): Promise<string>
  holdTask(input: TaskRef): Promise<void>
  cancelTask(input: TaskRef): Promise<void>
  confirmDispatch(input: DispatchConfirmation): Promise<void>
  onProjectChanged(listener: (projectId: string) => void): () => void
}

export type Reply<T> = { ok: true; value: T } | { ok: false; message: string }

export interface CodexHistoryMessage {
  id: string
  author: 'user' | 'assistant'
  text: string
}

export interface CodexMessagePage {
  messages: CodexHistoryMessage[]
  nextCursor: string | null
}
