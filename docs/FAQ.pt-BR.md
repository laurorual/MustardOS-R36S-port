# Perguntas frequentes

Para o MustardOS para R36S/R35S (port não oficial). English:
[FAQ.md](../FAQ.md).

Os nomes de menu abaixo são os do idioma Português (BR); a lista completa
de problemas conhecidos (em inglês) está em
[known-issues.md](known-issues.md).

## Instalação e modelos

**A tela fica preta (ou estranha) depois de gravar o cartão.**
O cartão começa com o modelo R35S/R36S **Panel 0**. Qualquer outro
modelo ou clone precisa ser escolhido: abra a partição de boot do cartão
no PC e rode o `select-model` (veja
[Outro modelo ou um clone](install.pt-BR.md#outro-modelo-ou-um-clone)). Não sabe qual é o seu? As
[R36S DTB tools](https://r36s.dpdns.org/dtbTools.html) ajudam a
identificar.

**Dá para abrir o cartão no Windows e copiar jogos?**
Sim, se você escolheu **exFAT** (ou FAT32) na primeira inicialização.
Cartões EXT4 precisam de programa extra no Windows. Jogos vão em
`ROMS/<sistema>` e BIOS em `MUOS/bios` ([Jogos e BIOS](install.pt-BR.md#jogos-e-bios)).

**Como atualizo sem perder jogos e saves?**
Com Wi-Fi: Aplicativos → Ferramentas de sistema → Buscar atualização
online. Sem Wi-Fi: copie o `.p2.img.gz` e o `.p2.img.sha256` da release
para `MUOS/update` no cartão e rode Aplicativos → Ferramentas de sistema
→ Instalar atualização do sistema. Deixe o console no carregador ou com
mais de 30 % de bateria.

**A atualização diz que falta espaço, ou "Falha no download" com o Wi-Fi
funcionando.**
Se a mensagem fala em `need 2.8 GB free on the card` ou em espaço
insuficiente, o cartão está cheio, não sem rede. As versões até a v1.3.2
precisam de cerca de 2,8 GB livres no cartão (2,3 GB para Instalar
atualização do sistema); as seguintes, de 1,8 GB (1,3 GB). Primeiro
recupere o espaço que as atualizações anteriores perderam (próxima
pergunta). Ainda falta? Apague ou mova alguns jogos (arquivos grandes de
PSX, Dreamcast ou PSP liberam espaço mais rápido) e rode Buscar atualização
online de novo. Uma tentativa que falhou não mexe em jogos, saves e
configurações.

**Como recupero o espaço do cartão que as atualizações ocuparam?**
Em cartões exFAT e FAT32, cada atualização até a v1.3.2 deixou 1 GB
ocupado, sem nenhum arquivo para apagar (cartões EXT4 não têm o problema).

- **Se há espaço para atualizar:** basta atualizar. A v1.3.2.1 e as
  seguintes devolvem sozinhas o espaço perdido na primeira inicialização
  normal.
- **Se não há espaço para atualizar (v1.2.0 a v1.3.2):** use o script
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

## Relatar um problema

**Onde peço ajuda?**
Só nas [issues](https://github.com/laurorual/MustardOS-R36S-port/issues)
deste repositório, nunca à equipe do MustardOS (Discord, fórum ou
GitHub): este port não é deles.

**O que colocar numa issue?**
O modelo do console (o que você escolheu no `select-model`), a versão do
port, o kernel (5.10 ou 4.4), o que você fez e o que aconteceu. Logs
ajudam muito: Aplicativos → Ferramentas de sistema → Diagnósticos, a
tarefa que gera um ZIP de diagnóstico no cartão para anexar. Ou desligue
pelo menu, coloque o cartão no PC e anexe o arquivo de `MUOS/log` que
couber (`network-last.log` para Wi-Fi e rede, `system/port.log` para
ports do PortMaster).

**Posso vender consoles ou cartões com este firmware?**
Não. Alguns emuladores têm licença só para uso não comercial.
