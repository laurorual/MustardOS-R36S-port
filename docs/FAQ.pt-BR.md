# Perguntas frequentes

Para o MustardOS para R36S/R35S (port não oficial). English:
[FAQ.md](../FAQ.md).

Os nomes de menu abaixo são os do idioma Português (BR); a lista completa
de problemas conhecidos (em inglês) está em
[known-issues.md](known-issues.md).

## Instalação e modelos

**Qual é o jeito mais fácil de instalar?**
Com o [MustardOS R36S Installer](https://github.com/laurorual/MustardOS-R36S-Installer/blob/main/README.pt-BR.md), o nosso
app para PC e Android: coloque o cartão no leitor, aperte **Instalar**,
escolha o seu console e espere. Ele baixa a versão mais nova sozinho.
Downloads e passos: [guia de instalação](install.pt-BR.md#instalar-com-o-app).

**Dá para fazer pelo celular?**
Sim, com Android 8 ou mais novo e um **leitor de cartão USB**, direto no
celular ou por um hub USB. O slot do próprio celular não funciona. Não há
app para iPhone.

**A tela fica preta (ou estranha) depois de instalar.**
O modelo do console gravado no cartão pode ser o errado. Coloque o cartão
de volta no leitor, aperte **Trocar o modelo do console** no app e tente
outro; não é preciso instalar de novo. Não sabe qual é o seu? As
[R36S DTB tools](https://r36s.dpdns.org/dtbTools.html) ajudam a
identificar. Sem o app, veja [Sem o app](install.pt-BR.md#sem-o-app),
passo 4.

**Dá para abrir o cartão no Windows e copiar jogos?**
Sim, se você escolheu **exFAT** (ou FAT32) na primeira inicialização.
Cartões EXT4 precisam de programa extra no Windows. Jogos vão em
`ROMS/<sistema>` e BIOS em `MUOS/bios` ([Jogos e BIOS](install.pt-BR.md#jogos-e-bios)).

**Como atualizo sem perder jogos e saves?**
Eles ficam em qualquer tipo de atualização.

- **Com Wi-Fi no console:** Aplicativos → Ferramentas de sistema → Buscar
  atualização online. Deixe o console no carregador ou com mais de 30 % de
  bateria.
- **Sem Wi-Fi:** desligue o console, coloque o cartão dele no PC ou
  celular, abra o [app instalador](https://github.com/laurorual/MustardOS-R36S-Installer/blob/main/README.pt-BR.md) e aperte
  **Atualizar**.

**Dá para voltar à versão anterior?**
Sim, se você atualizou com o app: coloque o cartão de novo no mesmo PC ou
celular e aperte **Voltar**. Só a última versão fica guardada lá.

Depois de voltar da v2.0.0 à v1.3.4.3, jogos, saves e quase todas as
configurações ficam como você deixou. Para ter as configurações exatamente
como eram antes da atualização, coloque o cartão no PC, descompacte
`MUOS/port/backup-2606.tar.gz` em `MUOS/port` (substitua o que estiver lá) e
copie os temas que você mudou de `MUOS/port/theme-old` para `MUOS/theme`.

**A atualização diz que falta espaço, ou "Falha no download" com o Wi-Fi
funcionando.**
Se a mensagem fala em `need 2.8 GB free on the card` ou em espaço
insuficiente, o cartão está cheio, não sem rede. As versões até a v1.3.2
precisam de cerca de 2,8 GB livres no cartão (2,3 GB para Instalar
atualização do sistema); as seguintes, de 1,8 GB (1,3 GB).

O caminho mais rápido é o [app instalador](https://github.com/laurorual/MustardOS-R36S-Installer/blob/main/README.pt-BR.md):
ele não precisa de espaço livre no cartão. Coloque o cartão no PC ou
celular e aperte **Atualizar**.

Para continuar pelo Wi-Fi, primeiro recupere o espaço que as atualizações
anteriores perderam (próxima pergunta). Ainda falta? Apague ou mova alguns jogos (arquivos grandes de
PSX, Dreamcast ou PSP liberam espaço mais rápido) e rode Buscar atualização
online de novo. Uma tentativa que falhou não mexe em jogos, saves e
configurações.

**Como recupero o espaço do cartão que as atualizações ocuparam?**
Em cartões exFAT e FAT32, cada atualização até a v1.3.2 deixou 1 GB
ocupado, sem nenhum arquivo para apagar (cartões EXT4 não têm o problema).

- **Se há espaço para atualizar:** basta atualizar. A v1.3.2.1 e as
  seguintes devolvem sozinhas o espaço perdido na primeira inicialização
  normal.
- **Se não há espaço para atualizar:** atualize com o
  [app instalador](https://github.com/laurorual/MustardOS-R36S-Installer/blob/main/README.pt-BR.md), que não precisa de
  espaço livre no cartão. O espaço perdido volta na primeira inicialização
  normal.
- **Sem espaço e sem o app (v1.2.0 a v1.3.2):** use o script
  [free-update-space.sh](https://github.com/laurorual/MustardOS-R36S-port/releases/download/v1.3.2.1/free-update-space.sh):
  1. Copie-o para a pasta `MUOS/init` do cartão.
  2. No console, ative o **Script de inicialização do usuário**, que fica
     nas configurações avançadas:
     - No menu principal, abra **Configuração**.
     - Deixe o cursor em **Geral**, mas não abra: aperte **X** (Avançado).
     - No aviso, escolha **Entendi** (o cursor começa em Cancelar) e
       aperte **A**.
     - Aperte **R1** até chegar à seção **Sistema**.
     - Desça até **Script de inicialização do usuário** e aperte para a
       direita para mudar para **Ativado**.
     - Aperte **B** e escolha **Salvar**.
  3. Reinicie e espere no menu. A tela fica preta por até um minuto e o
     console reinicia sozinho: não desligue nesse intervalo.
  4. Atualize. Depois, você pode desativar a opção, no mesmo lugar.

O script roda uma vez só e não mexe em jogos, saves nem configurações. O
que ele fez fica em `MUOS/log/free-update-space.log`, no cartão.

## Botões

**Meu console não tem botão Fn/Menu (R36H e outros).**
Configuração → Geral → **Substituto do botão Fn**: escolha Segurar Select
(Select segurado cerca de meio segundo sozinho age como Fn; um toque
rápido e as combinações com Select continuam sendo Select), L3 ou R3.
Funciona no menu e nos jogos (Fn+Start, o menu do jogo etc.).

**As teclas de volume ou outro botão não funcionam no meu modelo.**
Teste o kernel 4.4: Aplicativos → Ferramentas de sistema → **Trocar
kernel** (rode de novo para voltar ao 5.10). Depois abra uma issue com o
nome do modelo e o que acontece em cada kernel.

## Wi-Fi

**Quais adaptadores Wi-Fi funcionam?**
Testados: adaptadores USB Realtek **RTL8821CU**, **RTL8822BU** e
**RTL8812AU**. Os outros chips do [README](README.pt-BR.md) são
experimentais. A maioria dos R36S não tem Wi-Fi interno.

**O Wi-Fi conecta e cai depois de um tempo (ou fica reconectando).**
Desative a economia de energia do adaptador: Conectividade →
Configurações de rede → **Economia de energia** → Desativado e salve.
Alguns RTL8821CU se desconectam da porta USB com ela ativa (ela já vem
desativada nos que aparecem como `0bda:c811`). Se resolver, conte numa
issue o nome do seu adaptador.

**O Wi-Fi não encontra nenhuma rede.**
Ligue o adaptador direto na porta USB-C (sem hub: a porta tem pouca
energia), espere um minuto depois de ligar e procure de novo. Depois de
um reinício (não um desligar) o RTL8821CU às vezes não inicia: tire e
coloque de novo. Se continuar sem redes, abra uma issue e anexe o
`MUOS/log/network-last.log` do cartão (veja abaixo).

**Como copio jogos pelo Wi-Fi? Que endereço eu uso?**
Tudo fica em Configuração → Conectividade → Serviços web, com o console
conectado ao Wi-Fi. Ative um serviço: a lista mostra o endereço dele, e a
tela do serviço mostra também o endereço `.local`, a porta, o usuário e a
senha. O PC ou o celular precisa estar na mesma rede.
- **Painel Web** (o mais simples): digite o endereço no navegador, algo
  como `http://192.168.1.50` ou `http://muos.local`. Para enviar ou apagar
  arquivos, ele pede o código de Conectividade → Código do Painel Web.
- **Arquivos via SFTP**: num app de SFTP (FileZilla, WinSCP...), servidor
  `192.168.1.50`, porta **2022**, usuário **muos**, senha **muos**.
- **Shell seguro (SSH)**: `ssh root@192.168.1.50`, senha **root**.

Se `muos.local` não abrir (alguns celulares Android mais antigos), use o
número.

**Dá para usar a internet do celular em vez do Wi-Fi?**
Sim, com um celular Android: ligue-o na porta USB-C e ative o
**tethering USB** (ancoragem USB) no celular. Conectividade → Rede
cabeada mostra o endereço. O celular carrega pela bateria do console
nesse tempo, então a bateria acaba mais rápido.

## Bluetooth

**Não aparece Bluetooth, ou ele está apagado.**
O Bluetooth vem de um adaptador USB Wi-Fi + Bluetooth (testado: o
RTL8821CU). Fica apagado até esse adaptador estar ligado e pronto; não
precisa de rede Wi-Fi salva.

**O controle Bluetooth conecta mas não controla o jogo.**
No jogo ele é o Jogador 2. Escolha-o para o Jogador 1 no menu de pausa
do jogo: Settings → Input → Port 1 → Controller.

## Som

**Sem som no alto-falante num clone ou outro modelo.**
Tire o fone e rode Aplicativos → Ferramentas de sistema → Diagnósticos →
**Verificar entrada de fone**.

## Jogos

**Como preparo um cartão para o slot 2?**
O slot 2 é só para jogos; o sistema, as BIOS, os saves e os temas ficam
no cartão do slot 1. Formate o segundo cartão com uma partição em
**exFAT** (a escolha comum), FAT32 ou ext4; NTFS não é aceito. Coloque
os jogos numa pasta `ROMS`, com uma pasta por sistema, com os mesmos
nomes do cartão do slot 1 (`GBA`, `MD`, `PSX`...):

```
ROMS/
  GBA/
    jogo.gba
  MD/
    jogo.md
  PSX/
    jogo.chd
```

O console cria `ROMS`, `ARCHIVE` e `ports` no cartão na primeira vez que
o lê, e um cartão já organizado assim (vindo de outro aparelho com muOS,
por exemplo) funciona do jeito que está. Desligue o console antes de
tirar o cartão.

**Meus jogos de PlayStation estão em `.zip` ou `.7z`. Funciona?**
Sim (desde a v2.0.1, e também com os de Saturn). Na primeira vez que você
abre um deles, o console descompacta o jogo no cartão, o que leva até
um minuto e meio, e pergunta se quer apagar o arquivo compactado,
para economizar espaço, ou mantê-lo. Daí em diante, o jogo abre na hora.
Se você mantiver o arquivo e apagá-lo outro dia, o console pergunta o que
fazer com o jogo descompactado.
Para ocupar pouco espaço e não esperar nada, converta o disco para `.chd`
no PC.

**Jogos de PSP, Dreamcast ou Saturn estão lentos.**
O limite é o calor do chip. Jogue na bateria (carregar enquanto joga
esquenta o chip e o deixa mais lento); alguns jogos pesados continuam
lentos. Detalhes em [known-issues](known-issues.md#systems).

**Roda jogos de Nintendo 3DS?**
Alguns, com o [Pocket Native](https://github.com/whovian64/pocket-native)
(outro projeto, que não é um emulador). Ponha os jogos que você mesmo extraiu
(`.3ds`, `.cci` ou `.cia`) em `ROMS/3DS` e abra um deles em Explore → Nintendo 3DS. Na
primeira vez, o console baixa o Pocket Native (cerca de 35 MB, precisa de
Wi-Fi) e prepara o jogo, em cerca de um minuto; depois o jogo abre direto. Nos
primeiros minutos ele também prepara os gráficos e pode engasgar. Testado com
Super Mario 3D Land, em velocidade cheia. Toque em Fn para abrir o menu dele
(lá, o B confirma); Fn+Start fecha o jogo.

- Sem Wi-Fi? Copie o `pocket-native-handheld-…-aarch64.zip` dos
  [releases](https://github.com/whovian64/pocket-native/releases) dele para
  `MUOS/update`. Uma versão mais nova se instala do mesmo jeito.
- Jogo criptografado? Ele pode precisar do `aes_keys.txt` do seu console em
  `MUOS/bios/3ds`.

**Como coloco jogos de Doom e de RPG Maker?**
- **Doom:** copie o `.wad` (`doom.wad`, `doom2.wad`, ou um mod ao lado do jogo de
  que ele precisa) para `ROMS/DOOM`. Para um mod com vários arquivos, crie uma
  pasta com o nome terminado em `.doom` (`Meu Mod.doom`) com o `.wad` do jogo e
  todos os arquivos do mod: o menu mostra a pasta como um jogo só.
- **RPG Maker 2000 e 2003:** coloque a pasta do jogo num `.zip` e copie para
  `ROMS/EASYRPG`. Salve dentro do jogo: os saves ficam numa pasta ao lado do
  `.zip`. Os RPG Makers mais novos (XP, VX, MV, MZ) não funcionam assim; alguns
  jogos deles estão no PortMaster.

**Onde foi parar o gerenciamento de cores?**
O MustardOS o removeu na 2612 Supernova (v2.0.0 deste port). Os cores que você
baixou por ele continuam funcionando. Os cores e emuladores de todos os
sistemas vêm com o firmware; escolha um com **X** (Opções) num jogo ou pasta →
**Núcleo do conteúdo**. Mais programas em Aplicativos → Ferramentas de sistema → Extras.

**Como deixo um jogo lento mais rápido?**
Desde a v2.0.0, aperte **X** (Opções) no jogo (ou na pasta) e abra **Desempenho**: um
nível ajusta processador, gráficos e memória juntos. Os padrões já foram
escolhidos para cada sistema.

## Relatar um problema

**Onde peço ajuda?**
Só nas [issues](https://github.com/laurorual/MustardOS-R36S-port/issues)
deste repositório, nunca à equipe do MustardOS (Discord, fórum ou
GitHub): este port não é deles.

**O que colocar numa issue?**
O modelo do console (o que você escolheu ao instalar), a versão do
port, o kernel (5.10 ou 4.4), o que você fez e o que aconteceu. Logs
ajudam muito: Aplicativos → Ferramentas de sistema → Diagnósticos, a
tarefa que gera um ZIP de diagnóstico no cartão para anexar. Ou desligue
pelo menu, coloque o cartão no PC e anexe o arquivo de `MUOS/log` que
couber (`network-last.log` para Wi-Fi e rede, `system/port.log` para
ports do PortMaster).

**Posso vender consoles ou cartões com este firmware?**
Não. Alguns emuladores têm licença só para uso não comercial.
