# GT-B01 / T1 — QA da build T1, Experience First

**Estado:** implementado e testado no Studio, por roteiro. Nada foi publicado. U-GATE, D-GATE e W-GATE continuam pendentes. **Se é divertido, só os criadores podem dizer:** [playtest de 8 a 12 minutos](../GT-B01-T1-PLAYTEST.md).
**Arquivo final:** `build/GravityTown-GTB01-T1-preview.zip`, com um único `.rbxlx` dentro. SHA-256 do lugar: `23098ac5ca2c039dd01444d51bc189bf1b916a39b97ad596c65080a4792539ec`; do ZIP: `7541477c921dab66e7856752f608802401db470b134dfd72ddfc1c8a442573e7`. Código do commit `9af3850`.
**Pedido:** [prompt da T1](../../prompts/GT-B01-T1-PLAYABLE-EXPERIENCE.md) · [cânone visual](../../references/VISUAL_CANON_LOCK.md) · [Experience Bible](../../systems/GT-B01-EXPERIENCE-BIBLE.md)
**Ambiente:** 29/12/2026, Windows 11, Roblox Studio, RTX 3060, 16 GB. Até dois jogadores, neste mesmo computador.

**Como ler.** PASS: rodou nesta branch e passou. FAIL: rodou e falhou. NOT RUN: não rodou. BASELINE: passou na build S e não foi repetido, porque nada daquilo mudou. BASELINE não é PASS.

## O que foi pedido e o que existe
| Pedido | O que há agora | Estado |
|---|---|---|
| 1. Movimento fluido, com Gravity Flow | 21 studs/s em 0,2 s; vira 27 sozinho, em linha reta; inclinação, passos, vento | feito |
| 2. Corrida, ar, âncora, pousos, parkour seguro | três muretas marcadas, puladas sem tecla; pouso conforme a queda. A âncora e o controle no ar são os da S, com o avanço da corrida mantido por um instante na decolagem | feito |
| 3. Coleta e entrega | a caixa passa de mão em mão, trava com som, e a entrega tem carimbo e recibo | feito |
| 4. Minimapa | ruas de verdade, norte para cima, próximo ponto, andar; abre um mapa grande | feito |
| 5. Tela limpa | uma missão por vez; distância em studs só no Assist Mode | feito |
| 6. Tutorial no próprio jogo | uma dica por vez, disparada pelo que o jogador faz | feito |
| 7. Entrada de Uptown | o Grand Dispatch Terminal, na rua onde se nasce | feito; T2 leva a linguagem às outras áreas |
| 8. Preservar o que funciona | contratos, IDs, preços, licenças, facções e salvamento iguais | conferido pela regressão abaixo |

## Testes
| Teste | Resultado |
|---|---|
| Textos (`check-strings`) e planta de Dropgate (`check-wards`) | PASS, 2.404 textos, 0 problemas |
| Unitários, onze grupos | PASS 294/294, no arquivo final |
| `WORLD` FLOW: velocidades, curva, carga pesada, as três muretas com carga frágil, dois lados | PASS 89/89 |
| `GT001`, física e relógio | PASS 46/46 |
| `TAPS`, toques curtos e passos | PASS 8/8 |
| `GT002LOOP`, contrato, carga e pagamento | PASS 52/52, no arquivo final |
| `GT004U`, primeiro turno | PASS 37/37, no arquivo final |
| `SIDES`, escolha de lado | PASS 66/66, no pacote anterior |
| `GTU01`, a primeira rua e o quarteirão | PASS 26/26 |
| `GTU06`, licenças, equipamento e cargas | PASS 106/106 |
| `WARD` ROOFLINE, o bairro da outra subida: os contratos seguindo o guia, com a gravidade virando | PASS 31/31, no arquivo final |
| `GT005`, salvar e voltar (memória do Studio) | 1 FAIL (29/35), depois PASS 35/35 duas vezes, no arquivo final (ver "Falha sem causa provada") |
| `WORLD` LIFT e CREW, elevador e carga em dupla | PASS 56/56 |
| `WORLD` YARD, RESCUE e OPERATION | PASS 117/117 |
| `WORLD` DIVIDE com o relógio do jogo, 60 s + 60 s | PASS 47/47, em 149 s |
| `ENTRY`, os primeiros 30 s em cada lado | PASS 5/5 e 5/5, no pacote anterior |

**Em que arquivo cada um rodou.** O pacote anterior é o do commit `97dbf9e`: a única diferença para o final é o guia na plataforma de lançamento (GT-B01-F5). Depois dessa mudança repeti os unitários e as suítes que leem o guia ou fazem essa subida, que são as linhas marcadas "arquivo final". As linhas sem marca rodaram em builds desta branch um pouco antes. Depois delas mudaram a descida das muretas e a placa de Dropgate, seguidas de FLOW, física, entrega e quarteirão; e a entrada, a cor da pedra, do vidro e da névoa, seguidas de `SIDES`, `ENTRY` e do primeiro turno.

**Não repetidos, de propósito (D-FAST-02):** as jornadas completas das duas cidades, os outros 29 bairros um a um, `LINKS`, `TOUR` e a rede ruim simulada. Ficam como BASELINE.

## Números
| | Medido |
|---|---|
| Do repouso à corrida | 0,18 a 0,20 s |
| Até a corrida longa | 0,84 a 1,32 s |
| Velocidade máxima, mãos vazias / carga pesada | 27,0 / 23,6 studs/s |
| Parar | menos de 0,6 s e 7 studs |
| Primeira encomenda na mão, depois que o avatar é do jogador | 1,5 s |
| Primeiro pagamento | 2,5 s |
| Três entregas seguidas | 24,5 s |
| Da escolha do lado até a cidade desenhada na tela: Uptown / Downtown, neste PC | 4,7 / 2,4 s |
| Arte para começar: Uptown / Downtown | 22,2 / 10,1 MB (limite de 25) |
| Desenho na chegada do terminal, neste PC | quadro típico de 16,7 ms, 99 % até 18,6 ms; 505.678 triângulos, 333 chamadas |

Os tempos de entrega são de um roteiro, que sabe o caminho e não lê. **Não são os de um jogador novo.** O desenho foi medido neste PC, e não diz nada sobre um celular.

## Comparação com as pranchas
Duas vistas reais do jogo, contra WORLD-01 A e HUD-03.

**A chegada, contra [WORLD-01 A](../../references/boards/GT-B01-WORLD-01-terminal-archipelago.png)** (a tela foi escondida para a foto):

![Grand Dispatch Terminal visto na chegada](gtb01/terminal-arrival-view.jpg)

**Jogando, contra [HUD-03](../../references/boards/GT-B01-HUD-03-cartographic-interface.png)** (quadro do [vídeo](../../progress-videos/2026-12-29_GT-B01_9af3850_v01_terminal-first-shift-roof7.mp4), sem retoque):

![Placa da missão, relógio de gravidade, minimapa com andares e carga](gtb01/hud-first-shift.jpg)


| Critério | Onde chegou | O que falta, e por quê |
|---|---|---|
| Arquitetura e proporção | saguão de ferro e vidro, torre-relógio no eixo, trem à esquerda, esteira em curva, escada e passarela | na prancha a nave é maior e segue além da torre; aqui ela tem 94 por 108 studs, para caber no pátio que já existia |
| Materiais e paleta | verde-petróleo, latão, pedra bege, madeira, placas pretas com fio dourado | as superfícies usam os materiais do Roblox; o desgaste fino da prancha pediria texturas enviadas ao Roblox, o que não está autorizado |
| Luz e atmosfera | céu azul no alto do vidro, janelas âmbar, lampiões quentes e névoa dourada atrás da torre | a névoa é mais fraca que na prancha, para não esconder o caminho; ao meio-dia do jogo a pedra parece mais cinza |
| Densidade e vida | caixas na esteira, triagem, funcionários | menos gente e menos objetos soltos que na prancha, para segurar o desenho |
| Interface | placa creme, relógio de gravidade no centro, mapa redondo com faixa de andar | sem as texturas de papel e metal da prancha: tudo é desenhado pelo jogo |
| Movimento | corrida inclinada, mureta, subida, caixa junto ao corpo | poses feitas por código; animação própria depende de envio ao Roblox |

Downtown ganhou só o contraste pedido: vagões vinho e a placa de direções em Dropgate. A estação da prancha C é da T2.

## Defeitos achados e corrigidos
| ID | Gravidade | O que acontecia | Conserto |
|---|---|---|---|
| GT-B01-F4 | P2 | Ao entrar, a cidade sem desenho aparecia por vários segundos antes do terminal | a tela de escolha fica na frente, com a vista do lado escolhido, até a chegada estar pronta (no máximo 9 s), e o desenho corre mais depressa atrás dela: de 17,1 para 4,6 s neste PC |
| GT-B01-F5 | P2 | Na plataforma de lançamento, nos 9 s antes da virada, o guia mandava voltar para o saguão (mais de 800 studs de caminho) em vez de esperar a subida até Roof 7 (74 studs). Achado na gravação. A regra vem da L: ela não conhecia plataformas no meio da rua | a rua que termina numa plataforma conta como caminho, e quem já está no ar é levado até onde o voo termina. Quem está coberto continua esperando coberto |
| GT-B01-F1 | P2 | Pular a mureta mais alta terminava num pouso forte, que machucaria uma carga frágil | a descida é conduzida a 17 studs/s até o chão |
| GT-B01-F2 | P2 | Uma aresta do guia atravessava o balcão do terminal | aresta removida; o unitário do mapa confere |
| GT-B01-F3 | P3 | Com a gravidade para cima, os textos mandavam dar a volta pela torre para ir ao mercado, e agora há um caminho seco pelo saguão | guia e textos corrigidos |
| GT-W-G3 | P2 | No topo do elevador, a seta apontava para a escada errada | o guia agora parte do cais mais próximo; visto em jogo: no alto, os pontos do mapa saem pela porta certa |

**Um teste mudou de premissa.** O unitário do quarteirão exigia que o caminho coberto até o mercado fosse pelo menos 1,3 vez o da rua. Com o saguão, ele tem 90 studs contra 85. A exigência de 1,3 passou para a torre (124 contra 79), e a do mercado virou "não mais que 1,3" (D-T1-01).

**Defeitos dos meus próprios roteiros:** `SIDES` e parte de `FLOW` rodaram uma vez sem o parâmetro que deixa cada jogador escolher o lado, e deram falhas falsas (25/68). O `FLOW` também lia, no começo de cada volta, a velocidade que sobrava da ida. Repetidos depois do conserto. No pacote anterior, `SIDES` também ficou parada uma vez, antes do primeiro teste: o roteiro do servidor não arrancou, com o jogo certo na tela dos dois clientes. A causa não foi achada; repetida, passou.

**Falha sem causa provada (GT-B01-K2).** Na primeira rodada no arquivo final, `GT005` deu 29/35: um entregador pegou a encomenda e não saiu do lugar por 8 s, e as outras cinco falhas vêm dessa. Repetida duas vezes sem mudar nada, deu 35/35. A suíte abre vários clientes ao mesmo tempo, e o PC chegou a 0,5 GB de memória livre, com outros programas em uso. Isso explicaria um cliente parado, mas eu não consegui provar.

## O que não foi testado
| Item | Estado |
|---|---|
| Diversão, clareza e conforto com gente jogando | **NOT RUN**, é o playtest |
| Celular físico, toque, gamepad | **NOT RUN**; só o simulador de telas do Studio |
| Salvamento real, internet real, jogo publicado | **NOT RUN** |
| Mais de dois jogadores | **NOT RUN** |

## Riscos abertos
Os do [backlog](../BACKLOG.md), seção GT-B01.
