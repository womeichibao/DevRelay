import { contextBridge, ipcRenderer } from 'electron'
import type { DevRelayApi, Reply } from '../shared/bridge'

async function invoke<T>(channel: string, payload?: unknown): Promise<T> {
  const reply: Reply<T> = await ipcRenderer.invoke(channel, payload)
  if (!reply.ok) throw new Error(reply.message)
  return reply.value
}

const api: DevRelayApi = {
  listProjects: () => invoke('project:list'),
  addProject: () => invoke('project:add'),
  getProject: (projectId) => invoke('project:snapshot', projectId),
  addRole: (input) => invoke('role:add', input),
  bindCodexChat: (input) => invoke('chat:bind-codex', input),
  readCodexHistory: (projectId, chatId, cursor) => invoke('chat:codex-history', { projectId, chatId, cursor }),
  watchCodexHistory: (projectId, chatId, watchId) => invoke('chat:watch-codex-history', { projectId, chatId, watchId }),
  stopWatchingCodexHistory: (watchId) => invoke('chat:stop-codex-history', watchId),
  onCodexHistoryChanged: (listener) => {
    const handler = (_event: Electron.IpcRendererEvent, watchId: string) => listener(watchId)
    ipcRenderer.on('chat:codex-history-changed', handler)
    return () => { ipcRenderer.removeListener('chat:codex-history-changed', handler) }
  },
  setSimulation: (input) => invoke('simulation:set', input),
  saveDraft: (input) => invoke('task:save-draft', input),
  holdTask: (input) => invoke('task:hold', input),
  cancelTask: (input) => invoke('task:cancel', input),
  confirmDispatch: (input) => invoke('task:confirm', input),
  onProjectChanged: (listener) => {
    const handler = (_event: Electron.IpcRendererEvent, projectId: string) => listener(projectId)
    ipcRenderer.on('project:changed', handler)
    return () => { ipcRenderer.removeListener('project:changed', handler) }
  },
}

contextBridge.exposeInMainWorld('devRelay', api)
