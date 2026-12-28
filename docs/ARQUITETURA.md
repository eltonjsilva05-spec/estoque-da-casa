# Arquitetura

O Estoque da Casa foi desenhado para ser **simples de manter**: toda a interface e a lógica vivem em uma única página HTML, e cada plataforma é apenas uma "casca" fina em volta dela.

```mermaid
flowchart TB
    subgraph web["web/index.html — o app"]
        UI["Interface (HTML/CSS)"]
        LOGIC["Lógica pura<br/>status, lista de compras, backup"]
        STORE["Persistência<br/>localStorage"]
        UI --> LOGIC
        UI --> STORE
    end

    subgraph android["Android (android/)"]
        WV["WebView nativa<br/>MainActivity.java"]
        BRIDGE["Ponte AndroidBridge<br/>copiar, compartilhar, salvar arquivo"]
    end

    subgraph windows["Windows (windows/)"]
        EL["Electron<br/>main.js"]
        NSIS["Instalador NSIS<br/>installer.nsi"]
    end

    WV -->|"carrega dos assets"| web
    BRIDGE -.->|"chamada pelo JavaScript"| UI
    EL -->|"loadFile"| web
    NSIS -->|"instala"| EL
```

## A página compartilhada (`web/index.html`)

Um único arquivo, sem frameworks e sem dependências, com três camadas bem separadas:

1. **Lógica pura** (início do `<script>`): funções sem acesso ao DOM nem ao armazenamento — `statusOf`, `suggestedQty`, `shoppingItems`, `makeBackup`, `parseBackup`, `shoppingListText`, `normalizeItem`, `normalizeExtra`, `fmtQty`. É essa parte que os testes automatizados exercitam (veja [BUILD.md](BUILD.md#testes)).
2. **Estado e persistência**: o estado é `{ items: [...], extras: [...] }`, salvo no `localStorage` na chave `estoqueDaCasa.v1`, no mesmo formato JSON do backup (veja [BACKUP.md](BACKUP.md#formato-do-arquivo)). Toda alteração salva imediatamente.
3. **Interface**: renderização direta no DOM (sem biblioteca), três abas (Estoque, Lista de compras, Backup), formulário de item em modal e avisos temporários (toast). Todo texto vindo do usuário é escapado antes de entrar no HTML.

Regras de negócio centrais:

- Situação do item: `qty <= 0` → **Acabou**; `qty <= min` → **Acabando**; senão **Em estoque**.
- Entra na lista de compras quem tem `qty <= min`, com sugestão `max(1, ideal − qty)`.
- "Comprei" soma a quantidade informada ao estoque; itens avulsos são independentes do estoque.

## Android (`android/`)

App nativo mínimo, **sem Gradle** e **sem permissão de internet**:

- `MainActivity.java`: uma `Activity` com uma `WebView` em tela cheia que carrega `file:///android_asset/index.html` (cópia de `web/index.html` feita no build). O `domStorage` fica ligado para o `localStorage` persistir entre aberturas.
- **Ponte `AndroidBridge`** (`@JavascriptInterface`), chamada pela página quando presente:
  - `copyText(texto)` — copia para a área de transferência;
  - `shareText(título, texto)` — abre o compartilhamento do Android;
  - `saveFile(nome, conteúdo)` — salva o backup na pasta Downloads (via `MediaStore` no Android 10+).
- Seletor de arquivo (`onShowFileChooser`) para importar backup pelo `<input type="file">` da página.
- `AndroidManifest.xml`: pacote `com.estoquedacasa.app`, `minSdk 24`, `targetSdk 36`, ícone e nome do app. Nenhuma permissão declarada.
- Os ícones (`res/mipmap-*/ic_launcher.png`) são **gerados no build** por `scripts/make-icons.py` e não ficam versionados.

A compilação é feita na mão com as ferramentas do SDK (`aapt2`, `javac`, `d8`, `zipalign`, `apksigner`) pelo `scripts/build-android.sh` — detalhes em [BUILD.md](BUILD.md#android-apk).

## Windows (`windows/`)

- `main.js`: processo principal do **Electron**. Abre uma janela com a mesma página (`app/index.html`, cópia gerada no build), com `nodeIntegration` desligado, `contextIsolation` e `sandbox` ligados. Links externos abrem no navegador padrão; o download do backup mostra o diálogo "salvar como".
- `installer.nsi`: instalador **NSIS** (MUI2, em português), por usuário, sem exigir administrador. Cria atalhos na área de trabalho e no menu Iniciar, registra o desinstalador e preserva os dados (`%APPDATA%`) ao desinstalar.
- `set-exe-icon.js`: grava ícone e informações de versão no `.exe` do app usando a biblioteca `resedit` (sem Wine/rcedit).
- `package.json`: configuração do `electron-builder` (alvo `dir` x64) e dependências de build (`electron`, `electron-builder`, `resedit`). O `package-lock.json` é versionado para builds reproduzíveis.
- `icon.ico`/`icon.png` também são gerados no build e não versionados.

Por que não usar o alvo NSIS do próprio electron-builder? No Linux ele exige Wine apenas para gerar o desinstalador. O fluxo atual empacota o app com o electron-builder e monta o instalador com o `makensis` nativo, o que funciona em qualquer máquina Linux/macOS e no CI. Veja [BUILD.md](BUILD.md#windows-instalador-exe).

## Ícones

A fonte do ícone é o desenho em `scripts/make-icons.py` (casinha branca com check sobre fundo verde) e a versão vetorial em [`assets/icon.svg`](../assets/icon.svg). O script gera, com Pillow, os mipmaps do Android e o `.ico`/`.png` do Windows. Como a publicação do repositório é só de arquivos de texto, **nenhum binário é versionado**: ícones, APK e instalador são sempre gerados no build.

## Decisões e limites

- **Sem sincronização, sem servidor, sem conta.** Os dados vivem no aparelho; a transferência é manual via backup JSON. Isso mantém o app privado e o código pequeno, ao custo de não haver uso simultâneo sincronizado.
- **Sem frameworks** na interface: um arquivo só, fácil de auditar e de portar para outra casca no futuro (por exemplo, uma PWA ou um app iOS com WKWebView reusariam a mesma página).
- **Formato de dados versionado** (`version: 1` no backup e na chave do `localStorage`), para permitir migrações futuras sem quebrar backups antigos.
