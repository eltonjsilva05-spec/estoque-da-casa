# Backup e transferência entre aparelhos

O Estoque da Casa guarda os dados **somente no aparelho** (celular ou PC). Não há conta nem sincronização na nuvem. O backup é a forma de:

- guardar uma cópia de segurança do seu estoque;
- transferir o estoque do celular para o PC (ou o contrário);
- recuperar os dados depois de trocar de aparelho ou reinstalar.

Tudo é feito na aba **Backup** do app.

## Exportar

Na seção **Exportar backup** você tem três opções — todas geram o mesmo conteúdo:

- **Copiar backup**: copia o texto do backup para a área de transferência. Cole onde quiser (uma nota, um e-mail para você mesmo, uma conversa...).
- **Baixar arquivo .json**: salva um arquivo chamado `estoque-da-casa-backup-AAAA-MM-DD.json`. No Android, ele vai para a pasta **Downloads**; no Windows, o app pergunta onde salvar.
- **Compartilhar**: envia o texto do backup pelo compartilhamento do sistema (Android) ou copia o texto (Windows, quando o compartilhamento não está disponível).

## Importar

Na seção **Importar backup**:

- **Importar texto colado**: cole o texto do backup na caixa e toque no botão.
- **Importar de arquivo**: escolha o arquivo `.json` exportado anteriormente.

O app mostra uma confirmação com a quantidade de itens do backup antes de concluir.

> **Atenção: importar substitui os dados atuais** do aparelho que recebe. Não há mesclagem. Se o aparelho de destino tiver dados que você quer manter, exporte um backup dele antes de importar.

## Transferir do celular para o PC (exemplo)

1. No celular, abra a aba **Backup** e toque em **Baixar arquivo .json** (ou **Copiar backup**).
2. Leve o arquivo/texto para o PC do jeito que preferir (cabo USB, e-mail para você mesmo, nuvem pessoal...). O app em si não envia nada.
3. No PC, abra a aba **Backup**, use **Importar de arquivo** (ou cole o texto e use **Importar texto colado**) e confirme.
4. Pronto: o PC passa a ter exatamente o mesmo estoque do celular naquele momento.

Para o caminho inverso (PC → celular), o processo é o mesmo, trocando os papéis.

Como não há sincronização, depois da transferência os dois aparelhos voltam a evoluir separadamente. Se você alterar os dois, a próxima importação vai sobrescrever um deles — por isso, o fluxo recomendado é tratar **um aparelho como principal** e usar o backup para espelhar no outro.

## Formato do arquivo

O backup é um JSON legível, com esta estrutura:

```json
{
  "app": "estoque-da-casa",
  "version": 1,
  "exportedAt": "2026-12-28T20:00:00.000Z",
  "items": [
    {
      "id": "i1a2b3c4",
      "name": "Café",
      "category": "Mercearia",
      "location": "despensa",
      "qty": 1,
      "unit": "pacote",
      "min": 1,
      "ideal": 3,
      "notes": ""
    }
  ],
  "extras": [
    {
      "id": "e5d6f7g8",
      "name": "Pilha AA",
      "qty": 4,
      "unit": "un",
      "done": false
    }
  ]
}
```

- `items`: os itens do estoque (`name`, `category`, `location`, `qty`, `unit`, `min`, `ideal`, `notes`).
- `extras`: os itens avulsos da lista de compras (`name`, `qty`, `unit`, `done`).
- `version`: versão do formato (atualmente `1`), para compatibilidade futura.
- `exportedAt`: data/hora da exportação, apenas informativa.

Na importação, o app valida o conteúdo: texto que não é um backup válido é recusado com um aviso, itens sem nome são ignorados e quantidades negativas viram zero. Você pode até editar o JSON na mão, se tiver cuidado de manter a estrutura.

## Cuidados com o arquivo de backup

- O backup contém a **lista do que você tem em casa**. Não é dado sensível como senha, mas trate o arquivo como um documento pessoal: evite deixá-lo em lugares públicos ou compartilhá-lo sem necessidade.
- Guarde pelo menos uma cópia fora do aparelho (por exemplo, na sua nuvem pessoal ou em um pen drive), principalmente antes de desinstalar o app no Android ou trocar de celular.
- Faça um backup novo depois de grandes atualizações no estoque — o arquivo antigo não se atualiza sozinho.
