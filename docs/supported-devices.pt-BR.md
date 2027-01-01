# Aparelhos suportados

English: [supported-devices.md](supported-devices.md).

O que esperar em cada console e adaptador: o que testamos, o que usuários relataram e o que deve funcionar mas ninguém testou ainda. Escolha o seu modelo como mostra o [guia de instalação](install.pt-BR.md#outro-modelo-ou-um-clone).

| Estado | Significado |
|---|---|
| ✅ Testado | testado por nós nos nossos aparelhos |
| 🟢 Funciona | um usuário relatou que funciona (veja a issue) |
| 🟡 Parcial | funciona, com ressalva (veja a observação) |
| ⚪ Não testado | deve funcionar (o sistema tem o DTB ou o driver), ninguém relatou ainda |
| ❌ Não suportado | não roda este sistema |

## Consoles e modelos

### R36S e placas parecidas

| Modelo (como no seletor) | Estado | Observações |
|---|---|---|
| **R36S-V12 2023-08-18 Panel 0** | ✅ Testado | O padrão (não precisa escolher). Nosso R35S, os dois kernels. |
| HL-R36H-V20 2024-05-18 | 🟢 Funciona | Um R36H roda o sistema (V20 ou V21 não informado). Sem botão Menu: use Configurações → Geral → Substituto do botão Fn (confirmado na v1.3.1, com o tethering USB do celular e a atualização online). (issue [#1](https://github.com/laurorual/MustardOS-R36S-port/issues/1), [#2](https://github.com/laurorual/MustardOS-R36S-port/issues/2), [#6](https://github.com/laurorual/MustardOS-R36S-port/issues/6)) |
| HL-R36H-V21 2024-11-18 | 🟢 Funciona | Um R36H roda o sistema (V20 ou V21 não informado). Sem botão Menu: use Configurações → Geral → Substituto do botão Fn (confirmado na v1.3.1, com o tethering USB do celular e a atualização online). (issue [#1](https://github.com/laurorual/MustardOS-R36S-port/issues/1), [#2](https://github.com/laurorual/MustardOS-R36S-port/issues/2), [#6](https://github.com/laurorual/MustardOS-R36S-port/issues/6)) |
| R36S-V12 2023-08-18 Panel 4 | 🟢 Funciona | v1.3.0, kernels 4.4 e 5.10, com um adaptador RTL8821CU. (issue [#4](https://github.com/laurorual/MustardOS-R36S-port/issues/4)) |
| R36S-V30 2025-18-11 2603 | 🟡 Parcial | Tela e controles funcionam (também em placas marcadas 2552). Wi-Fi interno: detectado desde a v1.3.1, conecta no hotspot do celular, ainda não no roteador de quem relatou. (issue [#3](https://github.com/laurorual/MustardOS-R36S-port/issues/3)) |
| HL-R46H-V22 2026-03-12 | ⚪ Não testado |  |
| R36S-V12 2023-08-18 Panel 4 (vfp 16, test) | ⚪ Não testado | Um timing de teste do Panel 4; escolha só se o Panel 4 mostrar falhas na tela. |
| R36S-V21 2024-12-18 2503 | ⚪ Não testado |  |
| R36S-V21 2024-12-18 2529 | ⚪ Não testado |  |
| R36S-V21 2024-12-18 2537 | ⚪ Não testado |  |
| R36S-V21 2024-12-18 2544 | ⚪ Não testado |  |
| R36S-V21 2024-12-18 2547 | ⚪ Não testado |  |
| R36S-V21 2024-12-18 2550 | ⚪ Não testado |  |
| R36S-V21 2024-12-18 2551 | ⚪ Não testado |  |
| R36S-V21 2024-12-18 2552 | ⚪ Não testado |  |
| R36S-V21 2024-12-18 2604 | ⚪ Não testado |  |
| R36S-V22 2024-12-18 | ⚪ Não testado |  |
| R36S-V22 2024-12-18 2534 | ⚪ Não testado |  |
| R36S-V22 2024-12-18 2535 | ⚪ Não testado |  |
| R36S-V22 2024-12-18 2545 | ⚪ Não testado |  |
| R36S-V22 2024-12-18 2548 | ⚪ Não testado |  |
| R36S-Y02 2024-12-18 | ⚪ Não testado |  |
| R36XX-V21 2024-12-18 | ⚪ Não testado |  |
| RK3326-D3 | ⚪ Não testado |  |

### Clones

Os nomes de clones terminam em "(clone)" no seletor de modelo. Com o kernel 5.10 (o padrão), os botões de volume dos clones e os analógicos de alguns modelos funcionam a partir da v1.3.4.2.

| Modelo (como no seletor) | Estado | Observações |
|---|---|---|
| R36S-V12 2023-08-18 Variant 1 Panel 3 A (clone) | ✅ Testado | Nosso clone, kernel 4.4 (não temos mais o aparelho: versões novas não foram testadas nele). |
| R36S-V12 2023-08-18 Variant 1 Panel 8 A (clone) | 🟢 Funciona | v1.3.4.1: botões, analógicos, som e suspensão. Os botões de volume precisam da v1.3.4.2. (issue [#12](https://github.com/laurorual/MustardOS-R36S-port/issues/12), [#13](https://github.com/laurorual/MustardOS-R36S-port/issues/13)) |
| R36S-V12 2023-08-18 Variant 2 Panel 1 A (clone) | 🟢 Funciona | v1.3.4.1, em uma placa marcada R36S-V20 2025-12-05 2604. Os analógicos e os botões de volume precisam da v1.3.4.2. (issue [#11](https://github.com/laurorual/MustardOS-R36S-port/issues/11)) |
| G80C-MB V1.1-20250319 Panel 8 (clone) | ⚪ Não testado |  |
| G80C-MB V1.1-20250319 Panel 9 (clone) | ⚪ Não testado |  |
| G80CA-MB V1.2-20250422 Panel 8 (clone) | ⚪ Não testado |  |
| G80CA-MB V1.2-20250422 Panel 9 (clone) | ⚪ Não testado |  |
| G80CA-MB V1.2-20250423 Panel 8 (clone) | ⚪ Não testado |  |
| G80CA-MB V1.2-20250423 Panel 9 (clone) | ⚪ Não testado |  |
| G80CA-MB V1.3-20251212 Panel 8 (clone) | ⚪ Não testado |  |
| R36S-V12 2023-08-18 Variant 2 Panel 1 (clone) | ⚪ Não testado |  |
| R36S-V12 2023-08-18 Variant 2, Y3506 2601 panel (test) (clone) | ⚪ Não testado | Novo na v2.0.1, ainda não testado em um console real: para clones em que o Variant 2 Panel 1 A não mostra imagem e cujo DTB original tem o painel do Y3506 2601. (issue [#24](https://github.com/laurorual/MustardOS-R36S-port/issues/24)) |
| R36S-V12 2023-08-18 Variant 3 Panel 3 (clone) | ⚪ Não testado |  |
| R36S-V12 2023-08-18 Variant 3 Panel A (clone) | ⚪ Não testado |  |

### Não suportados

- R36S-V20 2025-05-18 (clone; o DTB do cartão original é `rf3536k3ka.dtb`). O HL-R36H-V20 e o R36S-V20 2025-12-05 são outras placas e funcionam (o segundo como Variant 2 Panel 1 A, embora o DTB dele tenha o mesmo nome de arquivo).
- Qualquer console com o chip RK3326-S (também marcado PX30S), como o GKD Pixel 2 e o GameMT E6 mais novo: o bootloader deste sistema não inicia nele.
- Placas Y3506 ("soysauce")
- R50S
- Telas 720p e 1024x768

## Adaptadores Wi-Fi e Bluetooth

A maioria dos R36S não tem Wi-Fi interno: use um adaptador USB na porta USB-C. O que importa é o chip, não a marca; o ID USB (`lsusb` num PC) mostra o chip.

| Chip | ID USB | Produto | Rádios | Kernels | Estado | Observações |
|---|---|---|---|---|---|---|
| RTL8821CU | `0bda:c820` | genérico "802.11ac NIC" | Wi-Fi + Bluetooth | 4.4, 5.10 | ✅ Testado | O adaptador da nossa bancada. Bluetooth: fones, caixas de som, controles. |
| RTL8821CU | `0bda:c811` | genérico | Wi-Fi + Bluetooth | 4.4, 5.10 | 🟢 Funciona | Caía do USB com a economia de energia ligada; desligada por padrão desde a v1.3.1. (issue [#4](https://github.com/laurorual/MustardOS-R36S-port/issues/4)) |
| RTL8822BU | `2357:0115` | TP-Link "802.11ac NIC" | Wi-Fi | 4.4, 5.10 | ✅ Testado | 5 GHz funciona. |
| RTL8812AU | `2357:0101` | TP-Link Archer T4U AC1200 | Wi-Fi | 5.10 | ✅ Testado |  |
| RTL8188FTV | `0bda:f179` | LB-Link BL-WN151 | Wi-Fi | 4.4 | 🟢 Funciona | Num R36H, v1.3.0. (issue [#2](https://github.com/laurorual/MustardOS-R36S-port/issues/2)) |
| RTL8188EUS | `0bda:8179` | interno do R36S-V30 | Wi-Fi | 5.10 | 🟢 Funciona | Desde a v1.3.1.1 (roteadores WPA2/WPA3, velocidade normal). (issue [#3](https://github.com/laurorual/MustardOS-R36S-port/issues/3)) |
| RTL8723DU | `0bda:d723` | genérico "WiFi+Bluetooth 4.2" | Wi-Fi + Bluetooth | 5.10 | 🟢 Funciona | Num R36H, desde a v1.3.1.1: Wi-Fi e Bluetooth juntos. Cai da USB com a bateria do console baixa (cerca de 30 %): deixe o carregador ligado. (issue [#7](https://github.com/laurorual/MustardOS-R36S-port/issues/7)) |
| Outros Realtek: RTL8188EU/FTV, RTL8192CU, RTL8723BU, RTL8821AU, RTL8723AU, RTL8187; RTL8192SU (só 4.4) |  |  | Wi-Fi |  | ⚪ Não testado | Bluetooth de adaptadores Realtek além do RTL8821CU: não testado. |
| MediaTek MT7601U; famílias Ralink RT5370 e RT73; Atheros AR9271 (só 5.10) |  |  | Wi-Fi |  | ⚪ Não testado |  |

## Outras conexões

| Conexão | Estado | Observações |
|---|---|---|
| Segundo cartão (slot 2) para jogos | ✅ Testado |  |
| Tethering USB de celular Android (porta USB-C) | ✅ Testado | Conectividade → Rede cabeada: DHCP ou estático. |
| Adaptadores Ethernet USB | ⚪ Não testado |  |
| Função USB (MTP, ADB) com um PC | ✅ Testado | Estável no kernel 4.4; ainda não testada no 5.10. Tire antes o carregador da porta DC. |
| Direct Link (dois adaptadores Ethernet USB) | ⚪ Não testado | Nunca ligue a USB-C de dois consoles diretamente. |

## Testou outro modelo ou adaptador?

Abra uma [issue](https://github.com/laurorual/MustardOS-R36S-port/issues) com o modelo (ou o chip e o ID USB do adaptador), a versão do port e o kernel, e o que funcionou. O seu relato sobe o item nesta lista.
