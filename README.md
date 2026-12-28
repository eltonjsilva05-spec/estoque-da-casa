<p align="center">
  <img src="assets/icon.svg" alt="Ícone do Estoque da Casa" width="120">
</p>

<h1 align="center">Estoque da Casa</h1>

<p align="center">
  Controle o que tem em casa e descubra, sem esforço, o que precisa comprar no próximo mercado.
</p>

O **Estoque da Casa** é um aplicativo simples e **100% offline** para controlar o estoque de compras da casa. Você cadastra o que tem em casa (arroz, café, detergente, papel higiênico...), vai baixando as quantidades conforme usa, e quando um item chega ao **estoque mínimo** que você definiu, ele entra **sozinho na lista de compras**, já com a quantidade sugerida para repor até o nível ideal.

Disponível para **Android** (APK) e **Windows** (instalador `.exe`), com a mesma interface em português nos dois. Sem conta, sem cadastro, sem internet: os dados ficam salvos **no seu próprio aparelho**.

## Recursos

- **Cadastro completo de itens**: nome, categoria, quantidade atual, unidade (un, pacote, kg, L, rolo...), onde fica guardado, estoque mínimo, quantidade ideal e observações.
- **Botões + e −** para aumentar ou baixar a quantidade conforme você usa ou repõe.
- **Situação de cada item** de relance: _Em estoque_, _Acabando_ ou _Acabou_, com contadores no topo da tela.
- **Lista de compras automática**: item com quantidade igual ou abaixo do mínimo entra na lista com a sugestão `quantidade ideal − quantidade atual` (no mínimo 1).
- **Botão "Comprei"**: registra a compra (você pode ajustar a quantidade) e soma de volta ao estoque.
- **Itens avulsos** na lista: coisas que você quer comprar uma vez só (pilha, vela, um presente...), com marcação de comprado.
- **Busca e filtros** por nome, categoria e situação.
- **Copiar ou compartilhar a lista de compras** em texto, para colar no WhatsApp, bloco de notas etc.
- **Backup exportável/importável** em JSON (copiar/colar texto ou arquivo `.json`) para transferir o estoque entre o celular e o PC.
- **Privacidade de verdade**: nenhum dado sai do aparelho. O app Android nem sequer pede permissão de internet.

## Como funciona, em 30 segundos

1. Cadastre um item, por exemplo: **Café**, quantidade atual **1** pacote, estoque mínimo **1**, quantidade ideal **3**.
2. Como a quantidade (1) já é igual ao mínimo (1), o café aparece como _Acabando_ e entra na **Lista de compras** com a sugestão **"Comprar 2"**.
3. No mercado, você compra e toca em **Comprei**: o estoque volta para 3 e o item sai da lista.
4. Conforme o café é consumido, você toca no botão **−**. Quando chegar a 1 de novo, ele volta para a lista automaticamente.

O guia completo, tela a tela, está em [docs/GUIA-DO-USUARIO.md](docs/GUIA-DO-USUARIO.md).

## Instalação

Baixe os arquivos da versão mais recente na página de **Releases** deste repositório:

| Aparelho | Arquivo |
| --- | --- |
| Celular Android | `EstoqueDaCasa-Android.apk` |
| PC Windows | `EstoqueDaCasa-Windows-Instalador-v<versão>.exe` |

### Android

1. Baixe o arquivo `.apk` no celular e toque nele para instalar.
2. Como o app é distribuído fora da Play Store, o Android vai pedir permissão para **instalar apps desconhecidos** (o texto exato varia conforme a marca e a versão). Autorize apenas para o aplicativo que você usou para abrir o arquivo (navegador ou gerenciador de arquivos).
3. Conclua a instalação e abra o **Estoque da Casa**.

Requer Android 7.0 (API 24) ou mais recente.

### Windows

1. Baixe e execute `EstoqueDaCasa-Windows-Instalador-v<versão>.exe`.
2. O instalador não tem assinatura digital de empresa, então o **SmartScreen** do Windows pode mostrar um aviso de "aplicativo não reconhecido". Clique em **Mais informações → Executar assim mesmo**.
3. O assistente instala **só para o seu usuário** (não pede senha de administrador), cria atalhos na área de trabalho e no menu Iniciar e inclui desinstalador.

O passo a passo detalhado, incluindo atualização e desinstalação, está em [docs/INSTALACAO.md](docs/INSTALACAO.md).

> **Importante:** o celular e o PC **não se sincronizam**. Cada aparelho guarda os próprios dados. Para levar o estoque de um para o outro, use a aba **Backup** do app (exportar em um, importar no outro). Veja [docs/BACKUP.md](docs/BACKUP.md).

## Estrutura do projeto

```
estoque-da-casa/
├── web/
│   └── index.html            # o app inteiro (HTML/CSS/JS), compartilhado
├── android/                  # app Android nativo mínimo (WebView + ponte)
│   ├── AndroidManifest.xml
│   ├── res/values/strings.xml
│   └── src/com/estoquedacasa/app/MainActivity.java
├── windows/                  # app Windows (Electron) + instalador NSIS
│   ├── main.js
│   ├── installer.nsi
│   ├── set-exe-icon.js
│   └── package.json
├── scripts/
│   ├── build-android.sh      # compila, alinha e assina o APK (sem Gradle)
│   ├── build-windows.sh      # empacota o Electron e gera o instalador NSIS
│   ├── make-icons.py         # gera os ícones (requer Pillow)
│   └── requirements.txt
├── tests/
│   ├── logic.test.js         # testes da lógica (status, lista, backup)
│   └── dom-smoke.js          # teste de interface no Electron (headless)
├── docs/                     # documentação detalhada
├── assets/icon.svg           # ícone do projeto (os binários são gerados no build)
└── .github/workflows/        # CI e release (GitHub Actions)
```

A ideia central: **uma única página** (`web/index.html`) contém toda a interface e a lógica. No Android ela roda dentro de uma WebView nativa mínima; no Windows, dentro do Electron. Os detalhes estão em [docs/ARQUITETURA.md](docs/ARQUITETURA.md).

## Como compilar

Resumo (o guia completo, incluindo assinatura do APK, está em [docs/BUILD.md](docs/BUILD.md)):

```bash
# Testes da lógica (só precisa de Node.js)
node tests/logic.test.js

# Ícones (uma vez; os scripts de build também geram se faltarem)
pip install -r scripts/requirements.txt
python3 scripts/make-icons.py

# APK Android (requer JDK 17+ e Android SDK com build-tools 36.0.0
# e platforms/android-36; usa JAVA_HOME e ANDROID_HOME/ANDROID_SDK_ROOT)
bash scripts/build-android.sh
# -> dist/EstoqueDaCasa-Android.apk

# Instalador Windows (requer Node.js 18+ e makensis/NSIS no PATH)
bash scripts/build-windows.sh
# -> dist/EstoqueDaCasa-Windows-Instalador-v<versão>.exe
```

O repositório também traz **GitHub Actions**: o workflow de CI roda os testes e compila o APK e o instalador a cada push/pull request, e o workflow de release publica os dois arquivos numa release do GitHub quando uma tag `v*` (ex.: `v1.0.0`) é enviada.

## Testes

```bash
node tests/logic.test.js
```

São 7 testes automatizados da lógica pura extraída do próprio `web/index.html`: situação do item, quantidade sugerida, filtro da lista de compras, ida e volta do backup, rejeição de backup inválido, texto da lista e normalização de itens. Há ainda um teste de interface (`tests/dom-smoke.js`) que exercita o fluxo completo no Electron em modo headless — instruções em [docs/BUILD.md](docs/BUILD.md#testes).

## Privacidade

- **Offline por desenho**: o app não acessa a rede. O APK não declara permissão de internet e a versão Windows não faz requisições.
- **Dados locais**: tudo fica no `localStorage` do próprio aparelho (na WebView, no Android; no perfil do app, no Windows).
- **Sem contas, sem rastreamento, sem anúncios.**
- O único jeito de os dados saírem do aparelho é você mesmo exportar um backup — trate esse arquivo como qualquer documento pessoal, pois ele contém a sua lista de itens. Veja [docs/BACKUP.md](docs/BACKUP.md#cuidados-com-o-arquivo-de-backup).

## Limitações conhecidas

- **Sem sincronização** entre celular e PC (a transferência é manual, via backup). É uma decisão consciente para manter o app simples e privado.
- **Sem versão para iPhone/iPad ou macOS** por enquanto.
- O instalador do Windows **não é assinado** digitalmente, por isso o aviso do SmartScreen.
- O APK é distribuído fora da Play Store, por isso o Android pede a permissão de "apps desconhecidos".
- A versão 1.0.0 foi validada por testes automatizados, verificação de assinatura do APK e inspeção do instalador, mas **não foi testada pelo autor em um celular Android nem em um PC Windows reais** antes do lançamento. Se algo der errado no seu aparelho, abra uma issue contando o modelo/versão e o que aconteceu.

## Documentação

- [Guia do usuário](docs/GUIA-DO-USUARIO.md) — como usar cada tela e recurso.
- [Instalação](docs/INSTALACAO.md) — Android e Windows, atualização e desinstalação.
- [Backup e transferência](docs/BACKUP.md) — exportar/importar entre aparelhos e o formato do arquivo.
- [Arquitetura](docs/ARQUITETURA.md) — como o app é construído por dentro.
- [Build e assinatura](docs/BUILD.md) — compilar localmente, CI e chaves de assinatura.
- [Changelog](CHANGELOG.md) · [Como contribuir](CONTRIBUTING.md) · [Segurança](SECURITY.md)

## Licença

Distribuído sob a licença [MIT](LICENSE). Copyright © 2026 Elton.
