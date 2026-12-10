import { BrowserWindow, dialog, ipcMain, type IpcMainInvokeEvent } from 'electron'
import { pathToFileURL } from 'node:url'
import type { Reply } from '../shared/bridge'
import { fields, requiredText, UserError } from './application/input'
import type { Projects } from './storage/projects'
import { readVersion, resolveWorkspace } from './workspace/git'

export function registerIpc(documentPath: string, projects: Projects, getWindow: () => BrowserWindow | null) {
  const trustedUrl = pathToFileURL(documentPath).href

  function handle<T>(channel: string, run: (input: unknown, window: BrowserWindow) => T | Promise<T>) {
    ipcMain.handle(channel, async (event: IpcMainInvokeEvent, input: unknown): Promise<Reply<T>> => {
      const window = getWindow()
      const frame = event.senderFrame
      if (!window || event.sender !== window.webContents || frame !== event.sender.mainFrame || frame.url !== trustedUrl) {
        return { ok: false, message: '此页面无法调用工作台接口。' }
      }

      try {
        return { ok: true, value: await run(input, window) }
      } catch (error) {
        if (error instanceof UserError) return { ok: false, message: error.message }
        console.error(channel, error)
        return { ok: false, message: '操作失败，请重试。' }
      }
    })
  }

  handle('project:list', () => projects.list())
  handle('project:add', async (_input, window) => {
    const selection = await dialog.showOpenDialog(window, {
      title: '选择 Git 工作目录',
      buttonLabel: '添加项目',
      properties: ['openDirectory'],
    })
    const [directory] = selection.filePaths
    if (selection.canceled || !directory) return null
    return projects.add(await resolveWorkspace(directory))
  })
  handle('project:snapshot', async (input) => {
    const project = projects.get(requiredText(input, '项目', 100))
    const version = await readVersion(project.directory)
    return { project, roles: projects.roles(project.id), version }
  })
  handle('role:add', (input) => {
    const request = fields(input)
    projects.addRole({
      projectId: requiredText(request.projectId, '项目', 100),
      name: requiredText(request.name, '角色名称', 40),
      description: requiredText(request.description, '职责描述', 500),
    })
  })
}
