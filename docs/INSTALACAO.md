# Instalação

O Estoque da Casa é distribuído em dois arquivos, publicados na página de **Releases** deste repositório:

| Aparelho | Arquivo | Requisito |
| --- | --- | --- |
| Celular Android | `EstoqueDaCasa-Android.apk` | Android 7.0 (API 24) ou mais recente |
| PC Windows | `EstoqueDaCasa-Windows-Instalador-v<versão>.exe` | Windows 10/11 de 64 bits |

> Baixe os instaladores **somente** da página de Releases deste repositório (ou compile você mesmo a partir do código-fonte — veja [BUILD.md](BUILD.md)). Arquivos recebidos por outros canais podem ter sido alterados.

## Android

O app é distribuído fora da Play Store, então a instalação é feita a partir do arquivo `.apk`:

1. No celular, baixe o `EstoqueDaCasa-Android.apk` da release.
2. Toque no arquivo baixado para iniciar a instalação.
3. O Android vai avisar que o aplicativo que você usou para abrir o arquivo (navegador ou gerenciador de arquivos) **não tem permissão para instalar apps desconhecidos**. Toque em **Configurações** na própria janela de aviso e ative **Permitir desta fonte** (o texto exato varia conforme a marca e a versão do Android). Volte e toque no arquivo novamente.
4. Toque em **Instalar** e aguarde. Ao terminar, abra o **Estoque da Casa** pela tela inicial ou pela gaveta de aplicativos.

Notas:

- A permissão de "apps desconhecidos" vale só para o aplicativo que abriu o arquivo. Se preferir, você pode desativá-la depois da instalação, nas configurações do Android.
- O app **não pede nenhuma permissão** (nem internet, nem câmera, nem contatos). Se uma versão que você baixou pedir permissões, desconfie: não é o arquivo oficial.
- Alguns aparelhos mostram um aviso adicional do Play Protect para apps fora da Play Store. Isso é esperado para qualquer APK instalado manualmente.

### Atualizar no Android

Baixe o APK novo e instale por cima do atual, do mesmo jeito. Os seus dados são mantidos **desde que o APK novo seja assinado com a mesma chave** do que já está instalado (é assim nas releases oficiais). Se o Android recusar a atualização dizendo que as assinaturas não conferem, provavelmente um dos dois arquivos foi compilado com uma chave diferente — nesse caso, exporte um backup antes de qualquer desinstalação (veja [BACKUP.md](BACKUP.md)).

## Windows

1. Baixe o `EstoqueDaCasa-Windows-Instalador-v<versão>.exe` da release.
2. Execute o instalador. Como ele **não tem assinatura digital de empresa**, o SmartScreen do Windows pode mostrar a tela "O Windows protegeu o seu PC / aplicativo não reconhecido". Clique em **Mais informações** e depois em **Executar assim mesmo**.
3. Siga o assistente de instalação (em português). Você pode escolher a pasta; o padrão é a sua pasta de programas do usuário.
4. Ao final, o instalador oferece abrir o app e cria atalhos na **área de trabalho** e no **menu Iniciar**.

Notas:

- A instalação é **por usuário**: não pede senha de administrador e não altera nada fora do seu perfil.
- O app aparece na lista de aplicativos instalados do Windows como **Estoque da Casa**, com desinstalador próprio.

### Atualizar no Windows

Execute o instalador novo por cima da instalação atual. Os seus dados ficam em uma pasta separada do programa e são mantidos.

## Desinstalação

- **Windows**: desinstale pelo menu Iniciar (**Estoque da Casa → Desinstalar**) ou pelas Configurações do Windows. O desinstalador remove o programa e os atalhos, mas **mantém os dados** do estoque na pasta `%APPDATA%\Estoque da Casa`. Se quiser apagar tudo, exclua essa pasta manualmente depois de desinstalar.
- **Android**: desinstale como qualquer app (pressionar o ícone → Desinstalar). Isso **apaga os dados** do app no aparelho. Se quiser guardar o estoque, exporte um backup antes (veja [BACKUP.md](BACKUP.md)).

## Problemas comuns

**"O arquivo não pode ser aberto" / "aplicativo não instalado" (Android)**
Confira se o download terminou por completo e se o Android é 7.0 ou mais recente. Se já existe uma versão instalada assinada com outra chave, o Android bloqueia a instalação por cima — exporte um backup, desinstale a versão antiga e instale a nova.

**O antivírus implicou com o instalador (Windows)**
Instaladores sem assinatura digital às vezes são sinalizados por heurística. Baixe apenas da página de Releases deste repositório e, se quiser, compile o instalador você mesmo a partir do código-fonte ([BUILD.md](BUILD.md)).

**Instalei, mas o estoque está vazio**
É o esperado: o app começa vazio, sem itens de exemplo. Cadastre os seus itens ou importe um backup de outro aparelho ([BACKUP.md](BACKUP.md)).


## Se o Windows Defender bloquear o instalador

O instalador não tem assinatura digital paga, e o Windows Defender pode
colocá-lo em quarentena por detecção heurística (falso positivo) — foi o
que aconteceu com a v1.0.0 em um PC real. A partir da v1.0.1 o instalador
foi refeito de forma mais padrão para reduzir esse risco.

Se acontecer com você:

1. **Não desative o Defender.** Abra *Segurança do Windows > Proteção
   contra vírus e ameaças > Histórico de proteção* e anote o nome exato
   da ameaça detectada.
2. Baixe de novo o instalador mais recente da release oficial e confira
   se o nome do arquivo é o esperado.
3. Se preferir não instalar, use a **versão portátil**
   (`EstoqueDaCasa-Windows-Portatil-v<versão>.zip`): extraia a pasta
   inteira e abra `Estoque da Casa.exe`. Os dados ficam no mesmo lugar
   da versão instalada.
