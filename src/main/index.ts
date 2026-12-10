import { app, BrowserWindow } from 'electron'
import { mkdirSync } from 'node:fs'
import path from 'node:path'
import { registerIpc } from './ipc'
import { openDatabase } from './storage/database'
import { Projects } from './storage/projects'

let window: BrowserWindow | null = null
const documentPath = path.join(__dirname, '../../renderer/index.html')

function openWindow() {
  window = new BrowserWindow({
    width: 1320,
    height: 870,
    minWidth: 880,
    minHeight: 620,
    title: 'DevRelay',
    titleBarStyle: 'hidden',
    trafficLightPosition: { x: 18, y: 24 },
    backgroundColor: '#FDFDFC',
    webPreferences: {
      preload: path.join(__dirname, '../preload/index.js'),
      contextIsolation: true,
      nodeIntegration: false,
      sandbox: true,
    },
  })
  window.on('closed', () => { window = null })
  window.webContents.setWindowOpenHandler(() => ({ action: 'deny' }))
  window.webContents.on('will-navigate', (event) => event.preventDefault())
  void window.loadFile(documentPath)
}

app.name = 'DevRelay'
void app.whenReady().then(() => {
  const userData = app.getPath('userData')
  mkdirSync(userData, { recursive: true })
  const db = openDatabase(path.join(userData, 'devrelay.sqlite'))
  app.once('will-quit', () => db.close())
  registerIpc(documentPath, new Projects(db), () => window)
  openWindow()
  app.on('activate', () => {
    if (!window) openWindow()
  })
})

app.on('window-all-closed', () => {
  if (process.platform !== 'darwin') app.quit()
})
