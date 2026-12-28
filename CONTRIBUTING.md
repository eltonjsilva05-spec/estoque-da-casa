# Como contribuir

Obrigado pelo interesse no Estoque da Casa! Contribuições são bem-vindas:
correções, melhorias na interface, documentação e relatos de problemas.

## Antes de começar

- Leia o [README](README.md) e a [arquitetura](docs/ARQUITETURA.md) para
  entender como o projeto é organizado: **toda a interface e a lógica vivem
  em `web/index.html`**, e Android/Windows são apenas cascas em volta dela.
- Para mudanças grandes, abra uma issue antes para discutirmos a ideia.
- **Nunca** inclua em issues, commits ou pull requests: keystores, senhas,
  tokens ou backups com dados reais de alguém. Veja [SECURITY.md](SECURITY.md).

## Ambiente de desenvolvimento

Você não precisa compilar os instaladores para mexer no app:

1. Abra `web/index.html` direto no navegador — o app funciona assim, com os
   dados no `localStorage` do navegador.
2. Rode os testes da lógica (requer Node.js 18+):

   ```bash
   node tests/logic.test.js
   ```

Para compilar o APK ou o instalador do Windows, siga [docs/BUILD.md](docs/BUILD.md).

## Diretrizes de código

- **Sem frameworks e sem dependências novas** na página do app, salvo
  discussão prévia: um arquivo só, fácil de auditar, é uma decisão do projeto.
- A lógica pura (status, lista de compras, backup) fica separada do DOM,
  no início do `<script>` de `web/index.html`, para continuar testável.
- Mudou a lógica? **Adicione ou ajuste um teste** em `tests/logic.test.js`.
- Textos da interface e da documentação em **português (pt-BR)**.
- Não versionar binários nem arquivos gerados (ícones, APK, instalador,
  `node_modules`, `dist`): o `.gitignore` já cobre isso; os ícones são
  gerados por `scripts/make-icons.py`.
- Mantenha o app **offline e sem coleta de dados**: nada de analytics,
  chamadas de rede ou permissões novas sem discussão prévia.

## Relatando problemas

Abra uma issue contando:

- o que você fez, o que esperava e o que aconteceu;
- a plataforma e a versão (ex.: Android 14, modelo do aparelho; Windows 11);
- a versão do app (ex.: 1.0.0);
- se possível, uma captura de tela — **sem** mostrar dados pessoais que
  você não queira compartilhar.

## Pull requests

1. Faça um fork e crie uma branch a partir da principal
   (ex.: `corrige-lista-de-compras`).
2. Faça commits pequenos e com mensagens claras, em português ou inglês.
3. Garanta que `node tests/logic.test.js` passa.
4. Atualize a documentação e o [CHANGELOG.md](CHANGELOG.md) (seção
   "Não lançado") quando a mudança afetar o usuário.
5. Abra o pull request descrevendo o que mudou e como você testou.

Ao contribuir, você concorda que a sua contribuição seja distribuída sob a
licença [MIT](LICENSE) do projeto.
