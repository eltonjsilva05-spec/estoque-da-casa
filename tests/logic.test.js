// Testes da lógica pura do Estoque da Casa (extraída do index.html compartilhado).
// Uso: node tests/logic.test.js
const fs = require("fs");
const path = require("path");
const assert = require("assert");

const html = fs.readFileSync(path.join(__dirname, "..", "web", "index.html"), "utf8");
const script = html.match(/<script>([\s\S]*)<\/script>/)[1];
// Só a parte pura, antes do estado/DOM:
const pure = script.split("/* ---------- Estado")[0];
const sandbox = {};
new Function("window", pure + "\n;window.__logic = {statusOf, suggestedQty, shoppingItems, makeBackup, parseBackup, shoppingListText, normalizeItem, normalizeExtra};")(sandbox);
const L = sandbox.__logic;

let passed = 0;
function check(name, fn) { fn(); passed++; console.log("ok -", name); }

check("status: ok / acabando / acabou", () => {
  assert.strictEqual(L.statusOf({ qty: 5, min: 1 }), "ok");
  assert.strictEqual(L.statusOf({ qty: 1, min: 1 }), "low");
  assert.strictEqual(L.statusOf({ qty: 0, min: 1 }), "out");
  assert.strictEqual(L.statusOf({ qty: 0, min: 0 }), "out");
});

check("quantidade sugerida = ideal - atual, mínimo 1", () => {
  assert.strictEqual(L.suggestedQty({ qty: 1, ideal: 4 }), 3);
  assert.strictEqual(L.suggestedQty({ qty: 0, ideal: 2 }), 2);
  assert.strictEqual(L.suggestedQty({ qty: 2, ideal: 2 }), 1);
  assert.strictEqual(L.suggestedQty({ qty: 3, ideal: 1 }), 1);
});

check("lista de compras só inclui qty <= mínimo", () => {
  const items = [
    { id: "1", name: "Arroz", qty: 3, min: 1, ideal: 4, unit: "pacote" },
    { id: "2", name: "Café", qty: 1, min: 1, ideal: 3, unit: "pacote" },
    { id: "3", name: "Detergente", qty: 0, min: 2, ideal: 4, unit: "un" },
  ];
  const list = L.shoppingItems(items);
  assert.deepStrictEqual(list.map(s => s.item.name), ["Café", "Detergente"]);
  assert.deepStrictEqual(list.map(s => s.suggested), [2, 4]);
});

check("backup export/import faz round-trip fiel", () => {
  const state = {
    items: [{ id: "a", name: "Feijão", category: "Mercearia", location: "despensa", qty: 2, unit: "kg", min: 1, ideal: 3, notes: "carioca" }],
    extras: [{ id: "b", name: "Pilha AA", qty: 4, unit: "un", done: false }],
  };
  const back = L.parseBackup(L.makeBackup(state));
  assert.deepStrictEqual(back.items, state.items);
  assert.deepStrictEqual(back.extras, state.extras);
});

check("import rejeita texto inválido e ignora itens sem nome", () => {
  assert.throws(() => L.parseBackup("não é json"));
  assert.throws(() => L.parseBackup('{"foo":1}'));
  const parsed = L.parseBackup(JSON.stringify({ items: [{ name: "  " }, { name: "Sal", qty: "2", min: "1", ideal: "2" }], extras: [{ name: "" }] }));
  assert.strictEqual(parsed.items.length, 1);
  assert.strictEqual(parsed.items[0].qty, 2);
  assert.strictEqual(parsed.extras.length, 0);
});

check("texto da lista de compras", () => {
  const state = {
    items: [{ id: "1", name: "Café", qty: 1, min: 1, ideal: 3, unit: "pacote" }],
    extras: [{ id: "2", name: "Vela", qty: 2, unit: "un", done: false }, { id: "3", name: "Já comprei", qty: 1, unit: "un", done: true }],
  };
  const text = L.shoppingListText(state);
  assert.ok(text.includes("Café: comprar 2 pacote"));
  assert.ok(text.includes("Vela: 2 un"));
  assert.ok(!text.includes("Já comprei"));
  assert.ok(L.shoppingListText({ items: [], extras: [] }).includes("Nada para comprar"));
});

check("normalizeItem aplica padrões e não aceita negativos", () => {
  const it = L.normalizeItem({ name: " Açúcar ", qty: -5 });
  assert.strictEqual(it.name, "Açúcar");
  assert.strictEqual(it.qty, 0);
  assert.strictEqual(it.unit, "un");
  assert.strictEqual(L.normalizeItem({ name: "" }), null);
});

console.log(`\n${passed} testes passaram.`);
