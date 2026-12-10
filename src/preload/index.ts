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
}

contextBridge.exposeInMainWorld('devRelay', api)
