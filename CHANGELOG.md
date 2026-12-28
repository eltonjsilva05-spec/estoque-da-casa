# Changelog

Todas as mudanças relevantes deste projeto são registradas aqui.

O formato segue o [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/)
e o projeto usa [Versionamento Semântico](https://semver.org/lang/pt-BR/).

## [Não lançado]

## [1.0.1] - 2026-12-28

### Corrigido

- Instalador do Windows refeito para reduzir falso positivo do Windows
  Defender (a v1.0.0 foi colocada em quarentena como "Cavalo de Tróia" em
  um PC real, detecção heurística sobre o arquivo do instalador):
  removidos os comandos `taskkill` do instalador/desinstalador, compressão
  trocada de LZMA sólida para zlib e informações de versão completadas.
  O instalador continua sem assinatura digital, então o SmartScreen pode
  avisar e nenhum falso positivo pode ser descartado por completo.

### Adicionado

- Versão portátil para Windows (`EstoqueDaCasa-Windows-Portatil-v1.0.1.zip`):
  extrair a pasta e abrir o `.exe`, sem instalar.

## [1.0.0] - 2026-12-28

Primeira versão pública.

### Adicionado

- Cadastro de itens do estoque da casa: nome, categoria, quantidade atual,
  unidade, onde fica guardado, estoque mínimo, quantidade ideal e observações.
- Botões + e − para baixar/repor quantidades, com situação de cada item
  (Em estoque, Acabando, Acabou) e contadores no topo da tela.
- Lista de compras automática: itens com quantidade igual ou abaixo do
  mínimo entram na lista com a quantidade sugerida (ideal − atual, mínimo 1).
- Botão "Comprei" para registrar a compra e somar de volta ao estoque.
- Itens avulsos na lista de compras, com marcação de comprado e limpeza
  dos já comprados.
- Busca e filtros por nome, categoria e situação.
- Copiar/compartilhar a lista de compras em texto.
- Backup em JSON: exportar (copiar, baixar arquivo ou compartilhar) e
  importar (colar texto ou arquivo), para transferir entre aparelhos.
- App Android nativo mínimo (WebView + ponte para copiar, compartilhar e
  salvar o backup em Downloads), sem permissão de internet, Android 7+.
- App Windows com Electron e instalador NSIS em português, por usuário,
  com atalhos e desinstalador.
- Interface única em português (`web/index.html`) compartilhada pelas
  duas plataformas, funcionando 100% offline, com dados locais no aparelho.
- Testes automatizados da lógica e workflows de CI/release no GitHub Actions.
- Documentação completa: guia do usuário, instalação, backup, arquitetura
  e build/assinatura.

### Limitações conhecidas

- Sem sincronização entre celular e PC (transferência manual via backup).
- Instalador do Windows sem assinatura digital (aviso do SmartScreen) e
  APK distribuído fora da Play Store (permissão de "apps desconhecidos").
- Sem versão para iOS/macOS.
