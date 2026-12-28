// Teste de fumaça da interface no Electron (headless).
// Uso: xvfb-run -a npx electron tests/dom-smoke.js   (a partir de windows/)
const { app, BrowserWindow } = require("electron");
const path = require("path");

app.disableHardwareAcceleration();

const scenario = `
(async () => {
  const sleep = (ms) => new Promise(r => setTimeout(r, ms));
  const assert = (cond, msg) => { if (!cond) throw new Error("FALHOU: " + msg); console.log("ok -", msg); };
  const $ = (id) => document.getElementById(id);

  assert(document.body.innerText.includes("Seu estoque está vazio"), "começa vazio, sem dados de exemplo");

  // Cadastra Café: qty 1, mínimo 1, ideal 3 -> deve entrar na lista pedindo 2
  $("fab-add").click();
  $("f-name").value = "Café";
  $("f-category").value = "Mercearia";
  $("f-qty").value = "1";
  $("f-unit").value = "pacote";
  $("f-min").value = "1";
  $("f-ideal").value = "3";
  $("item-form").requestSubmit();
  await sleep(200);
  assert($("stock-list").innerText.includes("Café"), "item cadastrado aparece no estoque");
  assert($("stock-list").innerText.includes("Acabando"), "status Acabando quando qty == mínimo");
  assert($("buy-badge").textContent === "1", "badge da lista = 1");

  // Lista de compras sugere 2; Comprei soma e tira da lista
  document.querySelector('[data-view="lista"]').click();
  await sleep(100);
  assert($("shopping-auto").innerText.includes("Comprar 2 pacote"), "sugestão de compra = ideal - atual");
  document.querySelector('[data-act="bought"]').click();
  await sleep(200);
  assert($("shopping-auto").innerText.includes("Nada para repor"), "Comprei tira da lista");
  document.querySelector('[data-view="estoque"]').click();
  await sleep(100);
  assert($("stock-list").innerText.includes("Em estoque"), "após comprar, status Em estoque (qty 3)");

  // Diminuir com o botão - até acabar
  const dec = () => document.querySelector('[data-act="dec"]').click();
  dec(); dec(); dec();
  await sleep(200);
  assert($("stock-list").innerText.includes("Acabou"), "status Acabou em qty 0");
  assert($("buy-badge").textContent === "1", "voltou para a lista de compras");

  // Item avulso
  document.querySelector('[data-view="lista"]').click();
  $("extra-name").value = "Pilha AA";
  $("extra-qty").value = "4";
  $("extra-form").requestSubmit();
  await sleep(200);
  assert($("extras-list").innerText.includes("Pilha AA"), "item avulso adicionado");
  assert($("buy-badge").textContent === "2", "badge soma avulso");

  // Backup: exporta, apaga tudo, importa de volta
  document.querySelector('[data-view="backup"]').click();
  await sleep(100);
  const backup = $("export-text").value;
  const parsed = JSON.parse(backup);
  assert(parsed.items.length === 1 && parsed.extras.length === 1, "backup exportado tem item + avulso");
  localStorage.clear();
  $("import-text").value = backup;
  $("import-paste").click();
  await sleep(200);
  $("confirm-yes").click();
  await sleep(200);
  document.querySelector('[data-view="estoque"]').click();
  await sleep(100);
  assert($("stock-list").innerText.includes("Café"), "backup importado restaura o estoque");

  return "FASE A OK";
})()
`;

app.whenReady().then(async () => {
  const win = new BrowserWindow({
    show: false,
    webPreferences: { nodeIntegration: false, contextIsolation: true },
  });
  win.webContents.on("console-message", (_e, _level, message) => console.log("[página]", message));
  await win.webContents.session.clearStorageData();
  await win.loadFile(path.join(__dirname, "..", "web", "index.html"));
  try {
    console.log(await win.webContents.executeJavaScript(scenario));
    // Persistência: recarrega a página e os dados continuam (localStorage).
    const loaded = new Promise((r) => win.webContents.once("did-finish-load", r));
    win.webContents.reload();
    await loaded;
    await new Promise((r) => setTimeout(r, 300));
    const persisted = await win.webContents.executeJavaScript(
      "document.getElementById('stock-list').innerText.includes('Café')"
    );
    if (!persisted) throw new Error("FALHOU: dados não persistem após recarregar");
    console.log("ok - dados persistem após recarregar (localStorage)");
    console.log("DOM SMOKE OK");
    app.exit(0);
  } catch (err) {
    console.error(err.message || err);
    app.exit(1);
  }
});
