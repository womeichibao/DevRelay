import { app, BrowserWindow } from 'electron'
import path from 'node:path'

let window: BrowserWindow | null = null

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
      contextIsolation: true,
      nodeIntegration: false,
      sandbox: true,
    },
  })
  window.on('closed', () => { window = null })
  window.webContents.setWindowOpenHandler(() => ({ action: 'deny' }))
  window.webContents.on('will-navigate', (event) => event.preventDefault())
  void window.loadFile(path.join(__dirname, '../../renderer/index.html'))
}

app.name = 'DevRelay'
void app.whenReady().then(() => {
  openWindow()
  app.on('activate', () => {
    if (!window) openWindow()
  })
})

app.on('window-all-closed', () => {
  if (process.platform !== 'darwin') app.quit()
})
