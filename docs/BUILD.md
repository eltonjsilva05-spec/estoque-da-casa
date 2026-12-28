# Build e assinatura

Como compilar o APK Android e o instalador do Windows a partir do código-fonte, localmente ou no GitHub Actions.

## Visão geral

| Artefato | Script | Saída padrão |
| --- | --- | --- |
| APK Android | `scripts/build-android.sh` | `dist/EstoqueDaCasa-Android.apk` |
| Instalador Windows | `scripts/build-windows.sh` | `dist/EstoqueDaCasa-Windows-Instalador-v<versão>.exe` |

Os dois scripts são em Bash e rodam em Linux/macOS (no Windows, use WSL ou Git Bash). Eles geram os ícones automaticamente se faltarem e aceitam um caminho de saída alternativo como primeiro argumento.

Pré-requisitos comuns:

- **Python 3** com Pillow, para gerar os ícones:

  ```bash
  pip install -r scripts/requirements.txt
  python3 scripts/make-icons.py   # opcional: os scripts de build chamam se faltar
  ```

## Testes

Só precisa de Node.js (18+):

```bash
node tests/logic.test.js
```

Há também um teste de interface que roda o app no Electron em modo headless (requer as dependências de `windows/` instaladas e, em Linux sem tela, o `xvfb`):

```bash
cd windows && npm ci && cd ..
cp web/index.html windows/app/index.html   # a pasta windows/app é gerada no build
xvfb-run -a npx --prefix windows electron tests/dom-smoke.js
```

## Android (APK)

### Pré-requisitos

- **JDK 17 ou mais recente** (o projeto é compilado/testado com Temurin 21). Defina `JAVA_HOME` ou deixe `java`/`javac` no `PATH`.
- **Android SDK** com `build-tools;36.0.0` e `platforms;android-36`. Defina `ANDROID_HOME` (ou `ANDROID_SDK_ROOT`). Para instalar os componentes:

  ```bash
  sdkmanager "build-tools;36.0.0" "platforms;android-36"
  ```

  Alternativamente, os scripts aceitam uma estrutura local `tools/jdk` e `tools/sdk` na raiz do projeto (pasta ignorada pelo Git), útil para builds sem instalar nada no sistema.

### Compilar

```bash
bash scripts/build-android.sh
# ou: bash scripts/build-android.sh caminho/para/saida.apk
```

O script: gera os ícones se faltarem, copia `web/index.html` para os assets, compila e linka os recursos com `aapt2`, compila o Java com `javac`, gera o dex com `d8`, alinha com `zipalign`, assina com `apksigner` e verifica a assinatura e o `badging` do APK final. Não usa Gradle.

Variáveis de ambiente reconhecidas:

| Variável | Padrão | Uso |
| --- | --- | --- |
| `JAVA_HOME` | `tools/jdk` ou `PATH` | JDK usado na compilação |
| `ANDROID_HOME` / `ANDROID_SDK_ROOT` | `tools/sdk` | Raiz do Android SDK |
| `BUILD_TOOLS_VERSION` | `36.0.0` | Versão das build-tools |
| `ANDROID_PLATFORM` | `android-36` | Platform (android.jar) |
| `MIN_SDK` / `TARGET_SDK` | `24` / `36` | SDK mínimo/alvo gravados no APK |
| `ANDROID_KEYSTORE_PATH` | — | Keystore de assinatura (ver abaixo) |
| `ANDROID_KEYSTORE_PASSWORD` | — | Senha do keystore |
| `ANDROID_KEY_ALIAS` | `estoque-da-casa` | Alias da chave |
| `ANDROID_KEY_PASSWORD` | igual à do keystore | Senha da chave |

### Assinatura do APK

Todo APK precisa ser assinado, e o Android só aceita atualizar um app por cima do outro se **a assinatura for a mesma**. O script resolve a assinatura nesta ordem:

1. **Keystore fornecido por ambiente** — `ANDROID_KEYSTORE_PATH` + `ANDROID_KEYSTORE_PASSWORD` (e, se preciso, `ANDROID_KEY_ALIAS`/`ANDROID_KEY_PASSWORD`). É o caminho do CI e das releases oficiais.
2. **Keystore local** — se existir `keystore/estoque-da-casa.keystore` com a senha em `keystore/keystore-password.txt`, ele é usado. Essa pasta é ignorada pelo Git e **nunca** deve ser versionada nem compartilhada.
3. **Keystore efêmero** — se nada for fornecido, o script gera uma chave temporária na pasta de build e avisa no terminal. O APK instala e funciona, mas **não atualiza por cima** de um APK assinado com outra chave (e o próximo build efêmero também não atualiza este). Serve para testar e para forks; não serve para distribuir atualizações.

> **Quem mantém o projeto:** guarde o keystore oficial e a senha em local seguro e com backup. Se a chave se perder, não há como publicar atualizações instaláveis por cima das versões já distribuídas — os usuários teriam que desinstalar (perdendo os dados, se não tiverem backup) e instalar do zero.

### Segredos do GitHub Actions (opcionais)

Para o CI/release assinarem com a chave oficial, cadastre em **Settings → Secrets and variables → Actions** (os workflows já estão preparados; sem os segredos, cai no keystore efêmero):

| Segredo | Conteúdo |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64` | O arquivo `.keystore` codificado em base64 (`base64 -w0 estoque-da-casa.keystore`) |
| `ANDROID_KEYSTORE_PASSWORD` | Senha do keystore |
| `ANDROID_KEY_ALIAS` | Alias da chave (ex.: `estoque-da-casa`) |
| `ANDROID_KEY_PASSWORD` | Senha da chave (se for igual à do keystore, pode repetir o valor) |

Nunca coloque esses valores em arquivos do repositório, issues ou logs.

## Windows (instalador .exe)

### Pré-requisitos

- **Node.js 18+** com npm (o `package-lock.json` fixa as versões do Electron e do electron-builder).
- **NSIS** (`makensis`) no `PATH` — ex.: `sudo apt install nsis` no Ubuntu/Debian, `brew install makensis` no macOS — ou a variável `MAKENSIS=/caminho/makensis`, ou uma cópia local em `tools/nsis-root`.

### Compilar

```bash
bash scripts/build-windows.sh
# ou: bash scripts/build-windows.sh pasta/de/saida
```

O script: gera os ícones se faltarem, copia `web/index.html` para `windows/app/`, instala as dependências com `npm ci` (se ainda não estiverem instaladas), empacota o app Windows x64 com o electron-builder (alvo `dir`), grava ícone/versão no `.exe` com `resedit` e monta o instalador com o `makensis` a partir de `windows/installer.nsi`.

Por que não o alvo NSIS do electron-builder? No Linux ele exige Wine apenas para gerar o desinstalador. Com o `makensis` nativo, o instalador é gerado em qualquer Linux/macOS e no CI sem Wine.

O instalador **não é assinado** digitalmente (não há certificado de code signing no projeto), então o SmartScreen do Windows mostra o aviso de aplicativo não reconhecido — veja [INSTALACAO.md](INSTALACAO.md#windows).

## GitHub Actions

Dois workflows em `.github/workflows/`:

- **`ci.yml`** — a cada push e pull request: roda os testes da lógica e confere a sintaxe dos scripts; depois compila o APK e o instalador do Windows (em jobs separados, instalando Java, Python/Pillow, componentes do Android SDK e NSIS explicitamente) e publica os dois como *artifacts* da execução.
- **`release.yml`** — quando uma tag `v*` é enviada (ex.: `git tag v1.0.0 && git push origin v1.0.0`): roda os testes, compila os dois instaladores e cria a release no GitHub com o APK e o `.exe` anexados (se a release já existir, atualiza os arquivos).

Ambos usam os segredos de assinatura descritos acima quando presentes; sem eles, o APK sai com keystore efêmero.

## Publicar uma nova versão (checklist)

1. Atualize a versão nos lugares certos:
   - `android/AndroidManifest.xml` (`versionCode` +1 e `versionName`);
   - `windows/package.json` (`version`);
   - `windows/installer.nsi` (`APP_VERSION` e `VIProductVersion`);
   - `windows/set-exe-icon.js` (versão gravada no `.exe`).
2. Registre as mudanças no [CHANGELOG.md](../CHANGELOG.md).
3. Rode `node tests/logic.test.js`.
4. Envie a tag: `git tag vX.Y.Z && git push origin vX.Y.Z` — o workflow de release compila e publica os instaladores.
5. Confira a release gerada e ajuste as notas, se quiser.
