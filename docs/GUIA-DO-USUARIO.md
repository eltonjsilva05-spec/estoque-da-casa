# Guia do usuário

Este guia explica como usar o **Estoque da Casa** no dia a dia. A interface é a mesma no Android e no Windows.

## A ideia em uma frase

Você diz ao app **quanto tem**, **qual é o mínimo aceitável** e **quanto seria o ideal** de cada item. Quando a quantidade chega ao mínimo, o item entra sozinho na lista de compras, com a quantidade que falta para voltar ao ideal.

## As três abas

No topo da tela ficam três contadores (itens cadastrados, acabando/acabou e itens na lista de compras) e três abas:

- **Estoque** — tudo o que você tem em casa.
- **Lista de compras** — o que precisa repor, mais os itens avulsos. O número vermelho na aba mostra quantas coisas faltam comprar.
- **Backup** — exportar e importar os seus dados (veja [BACKUP.md](BACKUP.md)).

## Cadastrar um item

1. Na aba **Estoque**, toque em **+ Novo item**.
2. Preencha os campos:

   | Campo | O que significa |
   | --- | --- |
   | **Nome** (obrigatório) | Ex.: `Arroz`, `Detergente`, `Papel higiênico`. |
   | **Categoria** | Ex.: `Mercearia`, `Limpeza`, `Higiene`. Há sugestões, mas você pode escrever a sua. Serve para filtrar depois. |
   | **Onde fica** | Ex.: `despensa`, `geladeira`, `banheiro`. Ajuda a encontrar o item em casa. |
   | **Quantidade atual** | Quanto você tem agora. Aceita decimais (ex.: `1,5`). |
   | **Unidade** | Ex.: `un`, `pacote`, `kg`, `L`, `rolo`, `caixa`. Há sugestões, mas aceita texto livre. |
   | **Estoque mínimo** | Quando a quantidade chegar a esse valor (ou abaixo), o item entra na lista de compras. |
   | **Quantidade ideal** | Quanto você gostaria de ter em casa. A sugestão de compra é `ideal − atual`. Se você informar um ideal menor que o mínimo, o app ajusta o ideal para igual ao mínimo. |
   | **Observações** | Ex.: `marca preferida`, `sem açúcar`. |

3. Toque em **Salvar**.

> **Dica para escolher mínimo e ideal:** pense no consumo do mês. Se a casa usa 2 pacotes de café por mês, um bom cadastro é mínimo `1` e ideal `3`: quando sobrar 1 pacote, o app pede para comprar 2, e você nunca fica sem café.

## Baixar e repor quantidades

Na aba **Estoque**, cada item tem os botões **−** e **+** ao lado da quantidade:

- Tocou no **−**: a quantidade diminui em 1 (nunca fica negativa). Se com isso o item entrar na lista de compras, o app avisa na tela.
- Tocou no **+**: a quantidade aumenta em 1.
- Para ajustes diferentes de 1 (por exemplo, de `2,5 kg` para `1,8 kg`), use o botão **Editar** do item e altere a quantidade atual.

A etiqueta colorida mostra a situação de cada item:

- **Em estoque** (verde): quantidade acima do mínimo.
- **Acabando** (laranja): quantidade igual ou abaixo do mínimo, mas ainda há algo.
- **Acabou** (vermelho): quantidade zero.

Os itens que acabaram e os que estão acabando aparecem primeiro na lista do estoque.

## Buscar e filtrar

Na aba **Estoque** há uma caixa de busca (procura por nome, categoria e local) e dois filtros: por **categoria** e por **situação** (Em estoque / Acabando / Acabou). Combine os três como quiser.

## A lista de compras

A aba **Lista de compras** tem duas partes:

### Repor do estoque (automático)

Todos os itens com quantidade igual ou abaixo do mínimo aparecem aqui, mostrando quanto você tem em casa e a sugestão **"Comprar X"**. Para registrar a compra:

1. Confira a quantidade no campo **qtd.** (já vem preenchida com a sugestão; ajuste se comprou mais ou menos).
2. Toque em **Comprei**. A quantidade é somada ao estoque e, se ficar acima do mínimo, o item sai da lista.

### Itens avulsos

Coisas que você quer comprar uma vez só, sem cadastrar no estoque (pilha, vela, um presente...):

1. Preencha nome, quantidade e unidade no formulário **Itens avulsos** e toque em **Adicionar**.
2. No mercado, marque a caixinha do item quando comprar.
3. Depois, use **Limpar avulsos comprados** para remover os já marcados. Itens avulsos não marcados continuam na lista.

### Copiar ou compartilhar a lista

- **Copiar lista**: copia a lista em texto (reposição + avulsos não comprados) para você colar onde quiser.
- **Compartilhar lista**: no Android, abre o compartilhamento do sistema (WhatsApp, e-mail etc.); no Windows, copia o texto se o compartilhamento não estiver disponível.

Exemplo do texto gerado:

```text
Lista de compras — Estoque da Casa

Repor do estoque:
- Café: comprar 2 pacote (tem 1 em casa)
- Detergente: comprar 4 un (tem 0 em casa)

Itens avulsos:
- Pilha AA: 4 un
```

## Editar e excluir

- **Editar**: altera qualquer campo do item, inclusive mínimo e ideal.
- **Excluir**: remove o item do estoque (o app pede confirmação; não há como desfazer — se tiver dúvida, exporte um backup antes).

## Backup e troca de aparelho

Os dados ficam **somente no aparelho onde você usa o app**. O celular e o PC não se sincronizam. Para transferir ou guardar uma cópia de segurança, use a aba **Backup**: o passo a passo completo está em [BACKUP.md](BACKUP.md).

## Perguntas frequentes

**O app precisa de internet?**
Não. Ele funciona totalmente offline e não envia dado nenhum para fora do aparelho.

**Preciso criar conta?**
Não. É instalar e usar.

**O que acontece se eu desinstalar?**
No Windows, os dados são mantidos no computador mesmo após desinstalar (veja [INSTALACAO.md](INSTALACAO.md#desinstalação)). No Android, desinstalar normalmente apaga os dados do app. Nos dois casos, o seguro é exportar um backup antes.

**Posso usar a mesma lista no celular e no PC ao mesmo tempo?**
Não de forma sincronizada. O fluxo recomendado é usar um aparelho como principal (por exemplo, o celular, que vai ao mercado) e transferir o backup para o outro quando quiser consultar ou atualizar por lá. Lembre que importar um backup **substitui** os dados do aparelho que recebe.

**A quantidade pode ser decimal?**
Sim (ex.: `0,5 kg`). Os botões + e − andam de 1 em 1; para frações, edite o item.

**Errei a quantidade mínima/ideal. E agora?**
Toque em **Editar** no item e ajuste. A lista de compras se recalcula na hora.
