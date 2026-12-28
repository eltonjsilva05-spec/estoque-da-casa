# Política de segurança

## Versões suportadas

| Versão | Suporte |
| --- | --- |
| 1.0.x | Sim |
| Anteriores | Não |

Correções de segurança são publicadas na versão mais recente. Como o app é
offline e não tem servidor, "atualizar" significa instalar o APK/instalador
mais recente da página de Releases.

## Como relatar uma vulnerabilidade

Se você encontrar um problema de segurança (por exemplo, uma forma de um
arquivo de backup malicioso executar código ou vazar dados), **não abra uma
issue pública com os detalhes**. Em vez disso:

1. Use o recurso **"Report a vulnerability"** (relato privado) na aba
   **Security** deste repositório no GitHub, se estiver disponível; ou
2. Abra uma issue genérica pedindo um canal privado de contato, sem incluir
   detalhes exploráveis nem dados pessoais.

Descreva o problema, os passos para reproduzir e a versão afetada. A resposta
pode levar alguns dias — este é um projeto mantido por uma pessoa só.

## Modelo de segurança do app

- **Sem rede**: o app não faz requisições; o APK Android não declara
  permissão de internet. Não há servidor, conta nem coleta de dados.
- **Dados locais**: o estoque fica no `localStorage` do aparelho. Quem tem
  acesso ao aparelho desbloqueado tem acesso aos dados, como em qualquer app
  local sem senha.
- **Backup é um arquivo comum**: o JSON exportado não é criptografado.
  Trate-o como documento pessoal (veja [docs/BACKUP.md](docs/BACKUP.md)).
  Na importação, o conteúdo é validado e textos do usuário são escapados
  antes de entrar na interface.
- **Assinatura**: o APK oficial é assinado com a chave do mantenedor; o
  instalador do Windows não tem assinatura digital. Baixe os instaladores
  **somente** da página de Releases deste repositório — ou compile do
  código-fonte ([docs/BUILD.md](docs/BUILD.md)) e compare.
- **Chaves e segredos** (keystore, senhas, tokens) nunca fazem parte do
  repositório. Se você encontrar algo que pareça um segredo versionado,
  avise pelo canal privado acima.
