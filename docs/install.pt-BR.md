# Guia de instalação

O MustardOS para R36S/R35S é um **port não oficial**: a equipe do
MustardOS não dá suporte a ele. Dúvidas e relatos de problemas vão
somente para https://github.com/laurorual/MustardOS-R36S-port/issues.

English: [install.md](install.md).

## O que você precisa

- Um R36S ou R35S, original ou clone (escolha o seu modelo como abaixo).
  Testado até agora num R35S com a tela Panel 0 e no clone "R36S-V12
  2023-08-18 Variant 1 Panel 3 A"; em outros modelos a tela pode ficar
  preta ou embaralhada: nada estraga, basta voltar o cartão antigo.
- Um cartão microSD de 8 GB ou mais (de boa marca; o cartão do slot 1
  guarda o sistema e os seus saves).
- Um destes, com um leitor de cartão microSD:
  - um PC com Linux, ou com Windows 10 ou 11 (o app para Windows é
    experimental);
  - um celular Android (8 ou mais novo) e um leitor de cartão **USB**. O
    slot do próprio celular não funciona;
  - um Mac: [sem o app](#sem-o-app).
- Opcional: um adaptador Wi-Fi USB (para SFTP, hora automática,
  atualizações e, se ele tiver, Bluetooth); testado até agora com os
  chips Realtek RTL8821CU (Wi-Fi e Bluetooth), RTL8822BU e RTL8812AU; os
  outros estão na
  [lista de adaptadores](supported-devices.pt-BR.md). Um segundo microSD (FAT32 ou exFAT) para
  ROMs no slot 2.

Guarde o seu cartão original: a instalação apaga o cartão usado.

## Instalar com o app

O [MustardOS R36S Installer](https://github.com/laurorual/MustardOS-R36S-Installer/blob/main/README.pt-BR.md) baixa a versão
mais nova, grava o cartão e lê tudo de volta para conferir.

1. Baixe o app e abra:
   - **Linux:** [x86_64.AppImage](https://github.com/laurorual/MustardOS-R36S-Installer/releases/latest/download/MustardOS-R36S-Installer-x86_64.AppImage).
     Antes, permita a execução (propriedades do arquivo → Executável). Ele
     pede a sua senha na hora de gravar.
   - **Windows (experimental):** [windows-setup.exe](https://github.com/laurorual/MustardOS-R36S-Installer/releases/latest/download/MustardOS-R36S-Installer-windows-setup.exe).
     Se aparecer "O Windows protegeu o computador": Mais informações →
     Executar assim mesmo.
   - **Android:** [android.apk](https://github.com/laurorual/MustardOS-R36S-Installer/releases/latest/download/MustardOS-R36S-Installer-android.apk).
     Permita instalar desta fonte.
2. Coloque o cartão no leitor e aperte **Instalar**. **Tudo o que estiver
   no cartão será apagado.**
3. Escolha o seu console ([não sabe qual é?](#outro-modelo-ou-um-clone)) e
   espere o "Pronto!".

Sem internet nesse PC ou celular? "Usar um arquivo que já baixei" aceita o
arquivo `.img.xz` de qualquer
[release](https://github.com/laurorual/MustardOS-R36S-port/releases).

## Outro modelo ou um clone

A escolha comum é "R35S ou R36S original (Panel 0)". Para qualquer outro
console, aperte **Outro modelo ou clone** no app e escolha o seu (os
clones terminam em "(clone)"). Se não souber o seu modelo, as
[ferramentas de DTB do R36S](https://r36s.dpdns.org/dtbTools.html)
ajudam a identificá-lo.

**A tela ficou preta, ou o cartão vai para outro console?** Coloque o
cartão de volta no leitor, aperte **Trocar o modelo do console** e escolha
outro. Jogos, saves e configurações ficam.

Na primeira inicialização com outro modelo, o console reinicia uma vez
sozinho para aplicá-lo; num clone isso leva cerca de um minuto e
a tela pode ficar preta até reiniciar: não aperte nenhum botão.
Deixe o fone desconectado nessa inicialização: o sistema aprende como
a entrada de fone do seu console funciona.

## Sem o app

Para Mac, ou se você prefere outro programa. Se instalou com o app, pule
para a [Primeira inicialização](#primeira-inicialização).

1. Na [página de releases](https://github.com/laurorual/MustardOS-R36S-port/releases)
   baixe `MustardOS-R36S-port-<versão>.img.xz` e
   `MustardOS-R36S-port-<versão>.img.xz.sha256`. Conferência opcional no
   Linux/macOS: `sha256sum -c MustardOS-R36S-port-<versão>.img.xz.sha256`.
2. Grave o arquivo `.img.xz` no cartão com balenaEtcher, Rufus ou
   Raspberry Pi Imager ("Use custom"); eles descompactam sozinhos. No
   Linux sem eles:
   `xz -dc MustardOS-R36S-port-<versão>.img.xz | sudo dd of=/dev/sdX bs=4M conv=fsync status=progress`
   (sdX = o cartão; confira com `lsblk`).
3. Se o Windows oferecer "formatar" o cartão depois, responda **não**
   (as partições são do Linux).
4. **Não é um R35S/R36S com Panel 0?** Antes da primeira inicialização,
   abra no PC a partição pequena de boot do cartão (MUOSDIAG) e rode
   `select-model.bat` (Windows), `select-model.command` (macOS) ou, no
   Linux, `sh select-model.sh` num terminal nela; digite o número do seu
   modelo. Para trocar o modelo depois, rode de novo.

## Primeira inicialização

1. Coloque o cartão no **slot 1** (o slot de onde o aparelho inicia; na
   maioria marcado TF1/INT) e ligue. O logo mostra "MustardOS R36S /
   R35S, unofficial port" e depois abre a configuração inicial do
   MustardOS.
2. Ajuste **Data e hora** e **Idioma** (Português (BR)); **Perfis** e
   **Teste de botões** (confere cada botão) são opcionais. **Desligar**
   desliga sem instalar: a configuração inicial abre de novo no próximo
   início.
3. **Instalar** pergunta como formatar o armazenamento do cartão (jogos,
   saves, configurações):
   - **exFAT** (recomendado): Windows, macOS e Linux leem e gravam, então
     os jogos vão direto para as pastas `ROMS` do cartão.
   - **FAT32**: todo computador lê, mas nenhum arquivo passa de 4 GB.
   - **EXT4**: aguenta melhor uma queda de energia, mas o Windows não lê
     sem programas extras.

   O aparelho reinicia, o armazenamento cresce até ocupar o cartão inteiro
   e é formatado (alguns segundos), e aparece o menu do MustardOS com a
   data, o idioma e o perfil escolhidos.

   > **exFAT, FAT32 e queda de energia:** configurações, saves e a área de
   > atualização do sistema ficam nesse mesmo armazenamento. Esses
   > sistemas de arquivos não têm journal: se a bateria acabar ou o
   > console for desligado durante uma gravação (salvar o jogo, mudar uma
   > configuração, instalar uma atualização), arquivos podem se corromper
   > e, no pior caso, o cartão precisa ser gravado de novo. Desligue pelo
   > menu, mantenha a bateria carregada e faça cópia dos saves.
4. Wi-Fi (com o adaptador): Configuração → Conectividade → Rede Wi-Fi.

## Jogos e BIOS

Nenhum jogo ou BIOS acompanha o sistema; use apenas cópias de jogos que
você possui.

- **No PC (exFAT ou FAT32):** desligue o aparelho, coloque o cartão no
  leitor do PC e copie os jogos para `ROMS/<sistema>` e as BIOS para
  `MUOS/bios` na unidade de armazenamento (a grande; não mexa na unidade
  pequena de boot). Ejete o cartão antes de tirá-lo.
- **Pelo Wi-Fi (SFTP):** Configuração → Conectividade → Serviços web →
  Arquivos via SFTP → ligado. Conecte com FileZilla ou WinSCP: SFTP, o IP
  do aparelho, porta **2022**, usuário **muos**, senha **muos**. Jogos em
  `ROMS/<sistema>`, BIOS em `MUOS/bios`.
- **Num segundo cartão (slot 2):** cartão FAT32/exFAT com a pasta `ROMS`
  (`ROMS/<sistema>`); os jogos dele aparecem em Explorar conteúdo junto
  com os do cartão principal. Pode entrar e sair com o console ligado.
- **Pelo cabo USB (MTP, experimental):** em Configuração, deixe o
  cursor em Geral e aperte X (Avançado), escolha Entendi, aperte R1 até a
  seção Armazenamento e mude Função USB para MTP, com o adaptador Wi-Fi fora da porta USB-C; o
  armazenamento do cartão aparece no PC. **Tire antes o carregador da
  porta DC:** a porta USB-C sempre fornece 5 V, e o PC também. Volte a
  Função USB para Desativado para usar o adaptador Wi-Fi de novo.

Sistemas que precisam de BIOS: Sega CD (`bios_CD_U.bin`…), PC Engine CD (`syscard3.pce`), Dreamcast
(`dc/dc_boot.bin`, `dc/dc_flash.bin`), Saturn (`saturn_bios.bin`).
O PlayStation funciona sem BIOS; alguns jogos podem precisar de uma
verdadeira (`scph5501.bin` ou similar), usada primeiro quando existe.

## Atualizações

Só a partição do sistema muda; jogos, saves e configurações ficam, assim
como o modelo do console (e a escolha do undervolt). Nada é baixado sem
perguntar.

- **Com Wi-Fi:** Aplicativos → Ferramentas de sistema → "Buscar atualização
  online" mostra uma versão nova e pergunta antes de baixar e antes de
  instalar. Ela mostra o progresso, reinicia o aparelho duas vezes e leva
  cerca de 10 minutos: deixe ligado, no carregador ou com pelo menos 30 %
  de bateria. Se o sistema novo não chegar ao menu, a inicialização
  seguinte volta sozinha ao anterior.
- **Sem Wi-Fi:** desligue o console pelo menu, coloque o cartão dele no PC
  ou celular, abra o [app instalador](https://github.com/laurorual/MustardOS-R36S-Installer/blob/main/README.pt-BR.md) e
  aperte **Atualizar**. Não precisa de espaço livre no cartão. Antes, o app
  guarda a versão anterior no PC ou celular; para tê-la de volta, coloque o
  cartão outra vez no mesmo PC ou celular e aperte **Voltar**.
- **Sem Wi-Fi e sem o app:** copie
  `MustardOS-R36S-port-<versão>.p2.img.gz` e o `.p2.img.sha256` da release
  para `MUOS/update` no cartão (no PC com um cartão exFAT/FAT32, ou por
  SFTP) e use Aplicativos → Ferramentas de sistema → "Instalar atualização
  do sistema". Ela segue como a atualização por Wi-Fi.
- **Instalar do zero** apaga tudo o que está no cartão: copie antes
  `MUOS/save` e `MUOS/pickles`.

## Temas sem Wi-Fi

Copie o tema (`.muxthm`) para a pasta `ARCHIVE` do cartão, ao lado de
`ROMS` e `MUOS` (crie-a se ela não existir: a v1.3.4.1 e as anteriores
não a criam). Abra-o em Aplicativos → Gerenciador de pacotes e depois
escolha-o em Configuração → Personalização → Escolher tema.

## PortMaster e PICO-8

- **PortMaster:** Aplicativos → PortMaster baixa ports de jogos de PC
  feitos para portáteis Linux. A primeira abertura instala o PortMaster
  a partir do release oficial (Wi-Fi, cerca de 25 MB; sem Wi-Fi: copie
  antes o `muos.portmaster.zip` dos
  [releases do PortMaster](https://github.com/PortsMaster/PortMaster-GUI/releases)
  para `MUOS/update`; crie a pasta se ela não existir). Os ports instalados aparecem no sistema **Ports**;
  Fn+Start fecha um port. O PortMaster, as runtimes e os ports vêm do
  projeto PortMaster e dos seus autores.
- **PICO-8:** cartuchos (`.p8`, `.p8.png`) em `ROMS/PICO-8` rodam com o
  core livre Picante8 (o FAKE-08 é a outra opção). Se você tem o PICO-8
  oficial, copie o download para Raspberry Pi (`pico-8_*_raspi.zip`)
  para `MUOS/bios/pico8` e reinicie: escolha o core "PICO-8 - Standalone"
  para a pasta ou um cartucho, e Aplicativos ganha o **Splore**. O
  PICO-8 oficial não acompanha o sistema.

## Bom saber

- Sistemas pesados (PSP, Dreamcast, Saturn, N64) rodam melhor na bateria:
  o carregador esquenta o processador e ele reduz a velocidade.
- Configuração → Configurações perigosas → Undervolt reduz o calor; se
  algum jogo travar com ele ligado, desligue no mesmo lugar.
- Problemas conhecidos: [known-issues.md](known-issues.md).
- Senha de root (SSH, desligado por padrão): `root`. Troque-a se ligar o
  SSH.
