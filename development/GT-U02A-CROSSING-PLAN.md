# GT-U02.A — plano da primeira travessia até o Upper District

> **Plano e medição, feitos no GT-005 (26/12/2026).** Não é o bairro pronto. A implementação começa só depois da revisão dos criadores e dos gates técnicos ([prompt](../prompts/GT-U02A-ROOFLINE-TRAVERSAL.md)). O blockout abaixo existe em um arquivo separado e **não faz parte da build D**.

## 1. O que o jogador vai viver
Da Roof 7, quem olha para o oeste vê hoje uma cidade em que não se entra. No GT-U02.A, a primeira parte dela ganha rua. O jogador sai da praça pelo passeio do jardim, escolhe entre a escada coberta e a subida em UP, chega a uma doca a 90 studs de altura, cruza uma ponte com lojas, anda por uma rua com casas dos dois lados, entrega na porta de alguém e volta para casa. Sem corte, sem portal.

![Vista aérea anotada do blockout](../world/maps/roofline-aerial.jpg)

## 2. Medido no Studio
O blockout tem 261 peças simples ao lado da cidade real, com a física, o relógio e os controles do jogo. Um roteiro dirigiu o avatar pelos mesmos comandos de um jogador. **É medição em um computador, com um cliente; não é playtest de pessoas nem teste em celular.**

| Trecho | DOWN, a pé e coberto | UP |
|---|---:|---:|
| Central → passeio do jardim | 5,5 s pela rua | 8,3 s sob telhados |
| Passeio → doca, a 90 studs de altura | 17,6 s pela escada | **4,0 s pela coluna**, mais 1,3 s até o portão |
| Doca → ponte → Ridge Street | 8,8 s | 10,2 s |
| Ridge Street → Rooflight Station | 8,7 s | 9,0 s |
| **Central → fim do bairro** | **40,7 s** | **32,8 s** |
| Volta da estação até a doca | 18,7 s | 17,0 s |
| Doca → cidade | **1,9 s de queda até a rede**, mais 8,1 s a pé até a central | 7,2 s de escada e 3,5 s de galeria até a Roof 7 |
| **Volta completa** | **28,6 s**, pela queda | **27,7 s** até a Roof 7, sem sair dos telhados |

**Endereços, nas duas fases:** balcão da cordoaria a 3,3 s da doca; No. 3 a 5,3 s da rua; da travessa ao passadiço, 12,2 s; do passadiço à Net Loft, 11,8 s. A claraboia leva da rua ao passadiço em 1,9 s em UP, e do passadiço à rua em 0,6 s em DOWN.

**Segurança**
| Prova | Resultado |
|---|---|
| Entrar na coluna e empurrar para os 8 lados, em DOWN e em UP | 16 de 16 ficaram dentro das redes |
| Virar a gravidade no meio da subida e no meio da queda | 6 de 6 |
| Em UP, sair da doca, da ponte, da rua, dos pátios e da estação empurrando para os 4 lados | 40 de 40 |

A primeira versão deixava escapar 9 em 40: toda fresta entre duas redes, ou entre um guarda-corpo e o telhado, virou saída para o céu. A regra que fica para os próximos bairros é **rede encosta em rede, em fachada e em telhado** (D-065).

**Leitura**
- O trajeto principal fica entre 30 e 41 s, dentro da hipótese de 30 a 90 s do prompt. O UP economiza 8 s na ida. O DOWN economiza 12 s na volta. Nenhum caminho obriga a esperar.
- A subida usa cerca de metade do alcance lateral que o controle no ar permite (36 studs de vão contra uns 70 alcançáveis em 90 de altura). A margem é para celular e latência, que ainda não foram medidos.
- Na queda o alcance lateral é curto, uns 27 studs. Por isso a coluna é reta e a rede cobre os 36 studs do vão.
- A caixa da Roof 7 saiu da central, foi até o fim do bairro, voltou coberta em UP e foi paga na Roof 7. A travessia não mexe em carga, dono nem pagamento.

## 3. Traçado

![Planta do blockout](../world/maps/roofline-plan.png)

| Parte | O que é | Medidas |
|---|---|---|
| **Windlass Tower** | Torre da escada coberta, três voltas. Marco visível de toda a praça. Poço central reservado para o elevador de carga, só visual por enquanto | 24 × 24, 90 de altura |
| **Gallery** | Ponte coberta do mirante até a torre, no nível 60. É ela que liga a Roof 7 ao bairro em qualquer fase | 21 de comprimento |
| **The Drop** | Uma coluna só para subir em UP e descer em DOWN, com rede em cima, embaixo e dos lados, e anéis nas duas pontas | 36 × 34, 90 de altura |
| **Windlass Dock** | Chegada, checkpoint, placa do distrito e alguém que orienta | 22 × 58 |
| **Chandlers' Bridge** | Ponte habitada: corredor coberto no meio, balcões abertos com anéis dos lados | 104 de comprimento |
| **Ridge Street** | Rua principal com arcadas cobertas dos dois lados e casas de 24 a 32 de altura | 128 de comprimento |
| **Cooper's Cut** e **Laundry Court** | Travessa e pátio atrás das casas, com calçada coberta e rede acima | 98 × 34 cada |
| **Weathervane Walk** | Ligação elevada sobre a rua. Escadas cobertas pelos dois pátios, ou direto pela claraboia: subindo em UP, descendo em DOWN | 26 acima da rua |
| **Rooflight Station** | Fim da rua, segundo interior, segundo checkpoint. Dois portões fechados, com obra e placa: jardins ao norte, porto ao sul | 30 × 56 |

**Endereços:** Halyard & Daughter, cordoaria na ponte (interior 1) · No. 3, Cooper's Cut (casa, entrega na porta) · Net Loft, Laundry Court (oficina, entrega na porta) · Rooflight Station (interior 2).

**A rua gira 18° para o norte** de propósito: da Roof 7 e do mirante, a capital branca continua à vista ao lado do bairro novo.

## 4. Três vistas

| Chegada | Rua | Vertical |
|---|---|---|
| ![Chegada](../world/maps/roofline-arrival.jpg) | ![Rua](../world/maps/roofline-street.jpg) | ![Vertical](../world/maps/roofline-vertical.jpg) |
| **Sair da doca e ver a rua inteira.** Ponte com lojas, telhados em alturas diferentes, a torre da estação no fim. Referência: REF-U01 e REF-001 C | **Escala de gente.** Arcada coberta de um lado e do outro, céu e rede no meio, a ligação elevada cruzando. Referência: REF-001 B e VHS-03B | **O tamanho da queda.** Rede dourada, anéis, doca lá em cima. Referência: REF-008 A e B, VHS-03C |

São capturas do blockout, não arte final. Os pilares de pedra viram arcos como os do horizonte, e o dirigível precisa subir: aqui ele quase toca a rua.

## 5. Direção de arte
Imagens abertas para este plano: REF-U01; REF-001 A, B, C e D; REF-003 A; REF-006 A; REF-008 A, B, C e D; os quadros de VHS-01C, 03A, 03B, 03C, 04A e 04B; e as comparações [B/C](qa/gt004u/b-c.jpg) e [Roof 7](qa/gt004u/shift-roof7.jpg).

| Elemento | De onde vem | Tradução |
|---|---|---|
| Mesma cidade | Tijolo, pedra creme, ferro verde e latão de Clockgate e REF-U01 | Mesmos materiais compartilhados, sem textura nova por casa |
| O que é só de Roofline | REF-001 C (passarela, guincho, plataforma redonda com biruta) e VHS-03A | Madeira, telhas de ardósia, varandas, cata-ventos, varais e cabos de guincho. Mais vento e mais céu que a praça |
| Ponte habitada | REF-U01 (galerias de vidro sobre arcos) e VHS-03C | Lojas em mísulas, telhado de vidro e ferro, vida nos balcões |
| Lançamento e queda | REF-008 A e B (faixa amarela, anéis, chevrons) | Piso e placas da doca. O desenho avisa antes do texto |
| Interiores | REF-001 D e VHS-03B | Cordoaria com carretéis até o teto; estação com quadro de encomendas e janela para os jardins |

**Regra contra o efeito maquete:** nenhuma fachada se repete na mesma vista, toda porta tem altura de avatar e um número ou placa, e cada pátio tem um uso (lavar, consertar, secar rede).

## 6. Assets por ID
Do [catálogo](../assets/uptown/ASSET_CATALOG.md). Só este lote; nada mais é importado.

| Uso | READY | ADAPT |
|---|---|---|
| Doca e coluna | UPT-INF-011 GuardRailUpper45, UPT-INF-012 AnchorRings, UPT-INF-041 StationNetFrame, UPT-INF-050 VisitorsRack, UPT-PRP-028 DockBell | UPT-INF-042 StationNet (11 mil tri: refazer leve), UPT-ARC-013 Roof7Dock (só o guincho) |
| Torre | UPT-TRN-001 CargoLift2, UPT-TRN-009 Counterweight, UPT-TRN-010 GiantFan | UPT-ARC-011 LiftTower (6 mil tri: serve de estrutura) |
| Rua e pátios | UPT-ARC-027 WindowKit, UPT-PRP-029 ShopHangingSigns, UPT-INF-040 StreetLamp, UPT-PRP-025 Clothesline, UPT-PRP-007 ClothSacks | UPT-INF-051 StreetAwnings (12 mil tri: recortar), UPT-PRP-022 Planter |
| Interiores | UPT-PRP-014 RopeCoil, UPT-PRP-032 ShelfGoods, UPT-INF-053 LightKit, UPT-INF-034 DeliverySchedulePost, UPT-INF-020 StationTowerClock, UPT-PRP-012 WoodCrateKit | — |
| Gente | — | UPT-CHR-007 DockWorker, UPT-CHR-011 RoofResident, UPT-CHR-012 RoofMerchant, UPT-CHR-014 RoofNeighbor (mesmo método dos moradores atuais) |

**Fica de fora:** HouseKit, TerraceCity, HighQuarter e HighBridges são casas de fundo, de 14 a 45 mil triângulos, sem planta nem porta. Usá-las como rua repetiria o problema que os criadores apontaram. Arquitetura de rua continua desenhada por código, como em Clockgate.

## 7. Contratos propostos
Valores são hipótese, para testar com pessoas. Os atuais pagam 100, 120 e 140.

| Contrato | De → para | Direção | Créditos / Rep | Por quê |
|---|---|---|---:|---|
| Rope for the Loft | Central → Net Loft | UP ou coberto | 180 / 2 | Primeira entrega no bairro. Ida medida em 33 a 41 s |
| Number Three | Halyard → No. 3 | Nível | 130 / 1, uma vez por fase | Porta a porta: aprender a rua |
| Empty Spools | Rooflight Station → Central | DOWN ou coberto | 180 / 2 | Dá motivo para a queda e traz de volta |

O servidor já valida dono, posição, licença e recibo único. Faltam os três balcões e o requisito `CERTIFIED`, que o GT-005 já concede e guarda. Quem não tem a licença passeia pelo bairro; só não aceita os contratos de lá. **Recomendação minha:** trancar trabalho, não rua.

## 8. O que muda no código
1. **Limites do mundo por bairro** no lugar da caixa única (±90, teto 120). O blockout alargou a caixa inteira só para medir.
2. **Três aberturas em Clockgate:** o guarda-corpo do jardim em dois pontos e o parapeito oeste do mirante. As suítes do GT-U01 que varrem buracos precisam conhecer as travessias novas.
3. **Pacote de arte por bairro**, com silhueta. Os terraços 12 e 16 saem do horizonte e o dirigível precisa de outra rota: hoje ele passa a menos de 30 studs dos telhados.
4. **Balcões e contratos** em configuração, como os atuais.
5. **Fala do Nico** e uma placa que diga a verdade em cada fase da obra.

## 9. Orçamento do marco
Meta por vista, com o resto da cidade ligado: **até 300 draw calls e 400 mil triângulos**, o nível da pior vista atual. Isso só fecha se Clockgate virar silhueta quando o jogador estiver em Ridge Street, e o contrário. Texturas novas: até 30 MB. Pacote pronto antes de o jogador chegar à doca pelo caminho mais rápido.

## 10. Riscos
| Risco | Como tratar |
|---|---|
| Malhas geradas bloqueadas na versão publicada | Continua dependendo do dono. O modo simples precisa cobrir o bairro novo |
| Celular não medido | Nada de arte final do bairro antes do primeiro teste físico |
| Escada de três voltas pode cansar | Janelas para a praça em cada volta, patamar com banco no nível 60; elevador de carga depois |
| Dois clientes, latência e quem entra tarde | Não testados no blockout. Entram na suíte do GT-U02.A |
| Pagar demais por um caminho curto | Medir com pessoas antes de fixar |

## 11. Como repetir
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/build-place.ps1 -Project experiments/gtu02a-roofline/roofline-blockout.project.json -Output experiments/gtu02a-roofline/Roofline-blockout.rbxlx
```
Precisa da arte já gerada (`tools/build-art.ps1`). O traçado inteiro está em [`RooflineLayout.luau`](../experiments/gtu02a-roofline/RooflineLayout.luau). Abra, dê Play e ande; ou, no cliente, ponha o atributo `RooflineRun` do jogador em `OUT_DOWN`, `OUT_UP`, `WARD`, `SAFETY` ou `TURN` e leia `RooflineLog`.
