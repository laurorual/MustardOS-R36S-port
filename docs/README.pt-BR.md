# MustardOS para R36S/R35S (port não oficial)

<img width="1419" height="1064" alt="image" src="https://github.com/user-attachments/assets/b1360a12-6ab3-4816-a286-58b4a9ab863e" />


O [MustardOS](https://muos.dev) (muOS) para os portáteis R36S e R35S
(RK3326): uma imagem completa de cartão que inicia direto no menu do
MustardOS.

> **Port não oficial. Não é feito, aprovado nem suportado pela equipe do
> MustardOS.** Peça ajuda somente nas
> [issues](https://github.com/laurorual/MustardOS-R36S-port/issues) deste
> repositório, nunca no Discord, fórum ou GitHub do MustardOS.

English: [README.md](../README.md).

## Instalação

Use o [**MustardOS R36S Installer**](https://github.com/laurorual/MustardOS-R36S-Installer/blob/main/README.pt-BR.md), o
nosso app para PC e Android. Ele baixa a versão mais nova, grava o cartão
e confere tudo.

<img src="https://raw.githubusercontent.com/laurorual/MustardOS-R36S-Installer/main/docs/app.pt-BR.png" width="360" alt="O app instalador, pronto para atualizar um cartão">

| Seu aparelho | Baixar |
|---|---|
| PC com Linux | [x86_64.AppImage](https://github.com/laurorual/MustardOS-R36S-Installer/releases/latest/download/MustardOS-R36S-Installer-x86_64.AppImage) |
| PC com Windows 10 ou 11 (experimental) | [windows-setup.exe](https://github.com/laurorual/MustardOS-R36S-Installer/releases/latest/download/MustardOS-R36S-Installer-windows-setup.exe) |
| Celular Android (8 ou mais novo) com um **leitor de cartão USB** | [android.apk](https://github.com/laurorual/MustardOS-R36S-Installer/releases/latest/download/MustardOS-R36S-Installer-android.apk) |

1. Guarde o cartão original do console. Coloque outro microSD (8 GB ou
   mais) no leitor e abra o app. **Tudo o que estiver nesse cartão será
   apagado.**
2. Aperte **Instalar** e escolha o seu console. Não sabe? Comece por
   "R35S ou R36S original (Panel 0)".
3. Coloque o cartão no slot 1 e ligue. O primeiro início pergunta como
   formatar o armazenamento do cartão: **exFAT** é a escolha comum (os
   jogos vão direto para as pastas `ROMS` em qualquer PC).

**A tela ficou preta?** Coloque o cartão de volta no leitor, aperte
**Trocar o modelo do console** e tente outro. Não é preciso instalar de
novo.

No Mac, ou se você prefere o balenaEtcher, o Rufus ou o Raspberry Pi
Imager: [instalar sem o app](install.pt-BR.md#sem-o-app). Guia completo:
[install.pt-BR.md](install.pt-BR.md).

## Atualização

Jogos, saves, configurações e o modelo escolhido ficam.

- **Com Wi-Fi no console:** Aplicativos → Ferramentas de sistema → Buscar
  atualização online.
- **Sem Wi-Fi:** coloque o cartão no PC ou celular, abra o
  [app instalador](https://github.com/laurorual/MustardOS-R36S-Installer/blob/main/README.pt-BR.md) e aperte **Atualizar**.

Nenhum jogo ou BIOS acompanha o sistema.

## O que funciona

Testado nos aparelhos do próprio port:

| | |
|---|---|
| Consoles | R35S/R36S **Panel 0** (padrão); clone do R36S **R36S-V12 2023-08-18 Variant 1 Panel 3 A** (no kernel 4.4) |
| Sistema | MustardOS **2612 Supernova** com kernel Linux 5.10 e Vulkan (o 4.4 a uma opção do menu); estilos de menu, temas, idiomas, sleep, bateria, carregamento, fone, volume e brilho, temperatura de cor, ajustes do LED central, undervolt, atualização online |
| Jogos | Cerca de 30 cores libretro (do NES ao PlayStation, N64, arcade, DOS, ScummVM) e emuladores standalone para PSP, PlayStation, NDS, Dreamcast e Saturn; PortMaster; Scrappy (busca de capas); PICO-8 (Picante8, ou o seu PICO-8 oficial) |
| Armazenamento | Cartão no slot 1 (sistema e jogos); um segundo cartão no slot 2 para jogos |
| Wi-Fi | Adaptadores USB com **Realtek RTL8821CU**, **RTL8822BU** ou **RTL8812AU** (a maioria dos R36S não tem Wi-Fi interno) |
| Cabo | Tethering USB de um celular Android na porta USB-C (Conectividade → Rede cabeada: DHCP ou estático) |
| Bluetooth | Pelo adaptador RTL8821CU: fones, caixas de som, controles |

Experimental (não testado, retorno bem-vindo):

- **Outros modelos** do seletor: mais 22 placas do R36S e mais 12 clones
  (com "(clone)" no nome). Os clones no kernel 5.10.
- **Wi-Fi interno** do R36S-V30 (RTL8188EUS): funciona para um usuário.
- **Outros chips de Wi-Fi USB:** Realtek RTL8188EU/FTV, RTL8192CU,
  RTL8723BU, RTL8723DU, RTL8821AU, RTL8192SU (só no kernel 4.4), RTL8723AU, RTL8187; MediaTek
  MT7601U; famílias Ralink RT5370 e RT73; Atheros AR9271 (só no kernel
  5.10). Bluetooth de outros adaptadores Realtek.
- Adaptadores USB Ethernet (Conectividade → Rede cabeada) e Device Link;
  Função USB (MTP, ADB) no kernel 5.10 (estável no 4.4).

> **Cuidado com a porta USB-C (OTG):** ela sempre fornece 5 V (o hardware
> não deixa o software desligar). Com a Função USB (MTP, ADB) ligada a um
> PC, tire antes o carregador da porta DC, e nunca ligue a USB-C a outro
> console pela USB-C dele.

Não suportado: R36S-V20 2025-05-18 e qualquer console com o chip RK3326-S
(PX30S), placas Y3506 ("soysauce"), R50S, telas 720p e 1024x768.

Todos os modelos e adaptadores com o estado de cada um (testado,
relatado por usuários, não testado): [supported-devices.pt-BR.md](supported-devices.pt-BR.md).

Dúvidas (Wi-Fi caindo, sem botão Fn, Bluetooth…): [FAQ.pt-BR.md](FAQ.pt-BR.md).
Problemas conhecidos: [known-issues.md](known-issues.md) (em inglês).
Testou outro modelo ou adaptador? Abra uma
[issue](https://github.com/laurorual/MustardOS-R36S-port/issues) com o
modelo ou o chip do adaptador e se funcionou.

## Licenças

O código do port é MIT ([LICENSE](../LICENSE)); os demais componentes e
suas licenças: [LICENSING.md](LICENSING.md). O nome e os temas do
MustardOS são CC BY-NC 4.0, incluídos com permissão da equipe do
MustardOS. Alguns cores são só para uso não comercial: **este firmware
não pode ser vendido.** Cada release traz o código-fonte completo. Veja
[NOTICE](../NOTICE).

## Agradecimentos

A **equipe do MustardOS** fez o sistema em que este port se baseia: antikk, bitter_bizarro, corey, xonglebongle e [todos que contribuem com ele](https://muos.dev). O menu, o visual, as ferramentas e a ideia são deles. Se você gosta, apoie a equipe em [muos.dev](https://muos.dev).

Este port também se apoia no trabalho de:

| | |
|---|---|
| Kernel e hardware | [christianhaitian](https://github.com/christianhaitian/dArkOS) (dArkOS, kernel 4.4 e U-Boot), [djparentx](https://github.com/djparentx/dArkOSen-R36S) (dArkOSen, kernel DavOS 5.10), [lcdyk0517](https://github.com/lcdyk0517/arkos4clone) (arkos4clone), [ROCKNIX](https://github.com/ROCKNIX/distribution), e os autores dos drivers de Wi-Fi USB: [morrownr](https://github.com/morrownr), [kelebek333](https://github.com/kelebek333), [lwfinger](https://github.com/lwfinger) |
| PSP | [PPSSPP](https://github.com/hrydgard/ppsspp) (Henrik Rydgård), DavPSP ([djparentx](https://github.com/djparentx)), build de [jokubasver](https://github.com/jokubasver) |
| PlayStation | [DuckStation](https://github.com/stenzek/duckstation) (stenzek), DavStation ([djparentx](https://github.com/djparentx)), PCSX ReARMed ([notaz](https://github.com/notaz)) |
| Nintendo 64 | [Mupen64Plus](https://github.com/mupen64plus), [GLideN64](https://github.com/gonetz/GLideN64) (gonetz), [Mupen64Plus-pirry](https://github.com/pirrypirrypirry/Mupen64Plus-pirry-release) (pirrypirrypirry, sobre o trabalho de beebono) |
| Nintendo DS | DraStic (Exophase), [advanced_drastic](https://github.com/trngaje/advanced_drastic) (trngaje), [DSperate](https://github.com/beebono/DSperate) (beebono), [melonDS](https://github.com/melonDS-emu/melonDS); arte das telas do DraStic: [steward-fu](https://github.com/steward-fu/nds), 河馬, 皓, CrazySiz, 雯瑾文曦, Dana, FlyHoney, 背包胖熊, 小凱, Schmurtz, Totofaki, XK, tGecko, Aemiii91 |
| Dreamcast | [Flycast](https://github.com/flyinghead/flycast) (flyinghead), DavCast ([djparentx](https://github.com/djparentx)), build de jokubasver |
| Saturn | Yaba Sanshiro ([devMiyax](https://github.com/devmiyax)), [YabaSanshiro-pirry](https://github.com/pirrypirrypirry/yabasanshiro-pirry) (pirrypirrypirry) |
| Nintendo 3DS | [Pocket Native](https://github.com/whovian64/pocket-native) (whovian64) |
| Outros sistemas | [RetroArch / libretro](https://github.com/libretro/RetroArch), [ScummVM](https://github.com/scummvm/scummvm), [FinalBurn Neo](https://github.com/finalburnneo/FBNeo), MAME, [mGBA](https://github.com/mgba-emu/mgba), gpSP, [arqGBA](https://github.com/Arqulation/arqGBA), [Snes9x](https://github.com/snes9xgit/snes9x), [Genesis Plus GX](https://github.com/ekeeke/Genesis-Plus-GX), [PicoDrive](https://github.com/notaz/picodrive), [Gearsystem](https://github.com/drhelius/Gearsystem) (drhelius), [DOSBox Pure](https://github.com/schellingb/dosbox-pure), [fake-08](https://github.com/jtothebell/fake-08), e os autores de todos os outros cores |
| Ports e ferramentas | [PortMaster](https://github.com/PortsMaster/PortMaster-GUI), [Scrappy](https://github.com/saitamasahil/scrappy), [Syncthing](https://github.com/syncthing/syncthing), [ttyd](https://github.com/tsl0922/ttyd), [Buildroot](https://buildroot.org) |

A lista completa, com versões e licenças: [LICENSING.md](LICENSING.md). Obrigado
também a quem testa outros modelos e conta o resultado. Faltou alguém?
Avise em uma [issue](https://github.com/laurorual/MustardOS-R36S-port/issues).

Nenhum desses projetos faz, aprova ou dá suporte a este port.
