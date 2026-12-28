// Estoque da Casa — processo principal do Electron (Windows).
// App local/offline: os dados ficam no localStorage, neste computador.
const { app, BrowserWindow, dialog, shell } = require("electron");
const path = require("path");

function createWindow() {
  const win = new BrowserWindow({
    width: 1024,
    height: 760,
    minWidth: 360,
    minHeight: 520,
    autoHideMenuBar: true,
    backgroundColor: "#f4f6f3",
    title: "Estoque da Casa",
    icon: app.isPackaged
      ? path.join(process.resourcesPath, "icon.ico")
      : path.join(__dirname, "icon.ico"),
    webPreferences: {
      nodeIntegration: false,
      contextIsolation: true,
      sandbox: true,
    },
  });

  win.loadFile(path.join(__dirname, "app", "index.html"));

  // Links externos (se houver) abrem no navegador padrão, nunca dentro do app.
  win.webContents.setWindowOpenHandler(({ url }) => {
    if (url.startsWith("http://") || url.startsWith("https://")) {
      shell.openExternal(url);
    }
    return { action: "deny" };
  });

  // Download do backup: pergunta onde salvar, com o nome sugerido pela página.
  win.webContents.session.on("will-download", (_event, item) => {
    const suggested = item.getFilename() || "estoque-da-casa-backup.json";
    const target = dialog.showSaveDialogSync(win, {
      title: "Salvar backup do Estoque da Casa",
      defaultPath: path.join(app.getPath("downloads"), suggested),
      filters: [{ name: "Backup JSON", extensions: ["json"] }],
    });
    if (target) {
      item.setSavePath(target);
    } else {
      item.cancel();
    }
  });
}

app.whenReady().then(() => {
  createWindow();
  app.on("activate", () => {
    if (BrowserWindow.getAllWindows().length === 0) createWindow();
  });
});

app.on("window-all-closed", () => {
  if (process.platform !== "darwin") app.quit();
});
