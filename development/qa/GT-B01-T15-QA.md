# GT-B01 / T1.5 — QA da build Freedom of Movement

**Estado:** implementado e testado no Studio, por roteiro. Nada foi publicado. U-GATE, D-GATE e W-GATE continuam pendentes. **Se é gostoso de correr e de usar o gancho, só os criadores podem dizer:** [playtest de 8 a 12 minutos](../GT-B01-T15-PLAYTEST.md).
**Arquivo final:** `build/GravityTown-GTB01-T15-preview.zip`, com um único `.rbxlx` dentro. SHA-256 do lugar: `1612f2c5389ac1acdf6ad32576360606997b560c59ebac20d6dff17cc766f73b`; do ZIP: `8c7bcf1b6d61b305f4ce5dac366a308feaff23f04b41e09c3886b396ae655514`. Código do commit `ca2218d`.
**Pedido:** [prompt da T1.5](../../prompts/GT-B01-T15-FREEDOM-OF-MOVEMENT.md) · [Gravity Flow](../../systems/GT-B02-GRAVITY-FLOW-EXPLORATION.md) · [cânone visual](../../references/VISUAL_CANON_LOCK.md)
**Base:** a T1, commit `2801f5d` da branch `feature/gt-b01-t1-experience`. O arquivo da T1 não mudou.
**Ambiente:** 29/12/2026, Windows 11, Roblox Studio, RTX 3060, 16 GB. Até dois jogadores, neste mesmo computador.

**Como ler.** PASS: rodou nesta branch e passou. FAIL: rodou e falhou. NOT RUN: não rodou. BASELINE: passou na T1 e não foi repetido, porque nada daquilo mudou. BASELINE não é PASS.

## O que foi pedido e o que existe
| Pedido | O que há agora | Estado |
|---|---|---|
| Corrida expressiva e responsiva | ciclo de passos próprio: a passada cresce com a velocidade e o pé pousado anda para trás na mesma velocidade do chão, então não patina. O corpo inclina na arrancada, na freada e na curva, e os braços acompanham | feito |
| Saltos e aterrissagens | pose de salto conforme a subida ou a queda; os joelhos cedem conforme o impacto e a corrida volta na hora | feito |
| Gravity Hook | lançador de latão no braço, gancho e cabo. Olhe para um telhado e use `G`, `R2` ou o botão Hook | feito, no piloto Clockgate |
| Gancho nas duas gravidades | DOWN: sobe e pisa no telhado. UP: segura o corpo numa beirada, em vez de deixar subir até a rede | feito |
| Gancho com entregas e equipamento | funciona com carga; a pesada puxa mais devagar, a frágil chega inteira. Pagamento igual | feito |
| Rota vertical | Lamplighters' Walk, sobre os telhados de Clockgate, com escada para quem vai a pé, jardim, passagem atrás do relógio e o mirante North Dial | feito |
| Preservar T1, arte e HUD | terminal, contratos, IDs, preços, licenças, facções e salvamento iguais; o HUD ganhou um botão | conferido pela regressão abaixo |

## Como o gancho decide
- **Beiradas, e não argolas:** qualquer beirada estrutural marcada em Clockgate serve: telhados da rua, da praça e do terminal, passarelas e a borda de Upper Street. Não prende em objetos, moradores, redes, limites do mapa ou interiores.
- **O servidor confere tudo:** alcance de 38 studs, caminho livre para o corpo, chão atrás da beirada, espaço para ficar em pé, lado do jogador e estado. A marca na tela usa a mesma função: se ela aparece, o servidor aceita.
- **Fora do piloto** a tecla responde "The hook is only licensed in Clockgate", e nada acontece.
- **Não atravessa parede nem teleporta:** o corpo é puxado pela física, com velocidade e tempo limitados. Se algo prende, o cabo solta.
- **Solta em:** nova tecla do gancho, argola, volta à segurança, morte, fim do alcance ou beirada removida. Se a gravidade vira durante a subida, o cabo termina a viagem e segura.
- **Para desligar:** `Enabled = false` em `GravityConfig.Hook`. Durante um teste no Studio, o atributo `HookEnabled = false` em `ReplicatedStorage > GravityLab`, no lado do servidor. A rota a pé continua inteira.

## Testes
| Teste | Resultado |
|---|---|
| Textos (`check-strings`) | PASS: 2.416 textos, nenhum errado |
| Unitários, onze grupos | PASS: 311 de 311 |
| `WORLD` HOOK, dois jogadores de Uptown: as duas gravidades, recusas por alcance, parede, vazio e área, soltar, repetir a tecla, virada durante a subida, argola, volta à segurança, morte, cargas normal, frágil e pesada, um recibo só, desligar | PASS: 81/81 |
| `WORLD` FLOW e LIFT, um jogador de cada lado: velocidades, curva, muretas, parede, elevador, gancho recusado fora de Clockgate | PASS: 113/113 |
| `GT004U`, primeiro turno | PASS: 37/37 |
| `GT002LOOP`, contrato, carga e pagamento | PASS: 52/52, depois de três corridas com falha com o PC ocupado (veja abaixo) |
| `GTU01`, a primeira rua e o quarteirão | PASS: 26/26 |
| `GT001`, física e relógio | PASS: 46/46, depois de duas corridas com falha com o PC ocupado (veja abaixo) |
| `TAPS`, toques curtos | PASS: 8/8 |
| `ENTRY`, os primeiros 30 s em Uptown | PASS: 5/5 |
| `GTU06`, licenças, equipamento e cargas | PASS: 106/106 |
| `WARD` ROOFLINE, seguindo o guia com a gravidade virando | PASS: 31/31 |
| `GT005`, salvar e voltar (memória do Studio) | PASS: 35/35 |
| Telas de celular em pé e deitado, no simulador do Studio | PASS: nenhum botão cobre outro |

**Não repetidos, de propósito (D-FAST-02):** escolha de lado, Downtown, The Divide, pátio, resgate, operações, dupla e os outros bairros um a um. Nada deles mudou; ficam como BASELINE da T1.

## Números
| | Medido |
|---|---|
| Do repouso à corrida / até a corrida longa | 0,19 a 0,22 s / 0,85 a 0,87 s |
| Velocidade máxima, mãos vazias / carga pesada | 27,0 / 23,6 studs/s |
| Pular a mureta de 3 studs: velocidade mais baixa no caminho | 26,6 studs/s |
| Gancho em DOWN, da rua ao telhado | 1,28 s, pico de 58 studs/s |
| Gancho em UP, até segurar | 0,83 a 0,92 s |
| Gancho com carga pesada | 1,33 s, pico de 48 studs/s |
| Da rua ao balcão de Roof 7 com dois ganchos, por roteiro | 4,8 s |
| Condição da carga frágil depois do gancho | 100 de 100 |
| Atributos no corpo do jogador, no pior caso | sobram 50 dos 1.024 bytes; o maior nome possível pede 49 |
| Arte para começar em Uptown | 22,9 MB, com limite de 25 MB no teste |
| Desenho neste PC | na chegada do terminal: quadro típico de 16,7 ms, 99 % até 18,8 ms; 481.926 triângulos, 328 chamadas (T1: 505.678 e 333). No mirante: 16,7 ms, 182.762 triângulos, 140 chamadas |

Os tempos são de um roteiro, que sabe o caminho. **Não são os de um jogador novo.** O desenho foi medido neste PC, e não diz nada sobre um celular.

## Comparação com as pranchas
Quadros do [vídeo](../../progress-videos/2026-12-29_GT-B01-T15_ca2218d_v01_run-hook-lookout-roof7.mp4), sem retoque, contra [FLOW-02](../../references/boards/GT-B01-FLOW-02-movement-delivery.png) e [WORLD-01](../../references/boards/GT-B01-WORLD-01-terminal-archipelago.png).

![Corrida com a caixa nas costas, vista de lado](gtb01/t15-run.jpg)
![Os telhados de Clockgate e Tanner's Steps vistos do North Dial](gtb01/t15-lookout.jpg)
![Preso pelo gancho com a gravidade para cima](gtb01/t15-hook-up.jpg)

| Critério | Onde chegou | O que falta, e por quê |
|---|---|---|
| Corrida (FLOW-02 A) | corpo inclinado, passada longa, caixa nas costas, poeira no pé | a prancha tem mais peso no pé de apoio; uma animação própria pediria envio ao Roblox, o que não está autorizado |
| Voo e subida (FLOW-02 C) | cabo esticado, corpo solto atrás do braço do lançador | sem os rastros de ar da prancha durante a subida |
| Rota pelo telhado (WORLD-01 A) | escadas e passarelas de ferro, latão, tijolo, jardim e relógio | os objetos são menos variados que nas ruas |
| Camadas da cidade (WORLD-01 B) | do mirante se veem a rua, Tanner's Steps e o alto da cidade | os bairros distantes ainda são blocos simples até alguém se aproximar. T2 |

## Defeitos achados e corrigidos
| ID | Gravidade | O que acontecia | Conserto |
|---|---|---|---|
| GT-B01-F6 | P2 | A pose nova vale também na física: o quadril inclinado raspava na mureta, e o pulo caía de 27 para 8 studs/s | o corpo sobe durante o pulo; volta a 26,6 studs/s |
| GT-B01-F7 | P3 | Correndo contra uma parede, o peito inclinado encostava antes do corpo, e o avatar tremia | o corpo se endireita diante de uma parede |
| GT-B01-F8 | P2 | Um segundo gancho logo depois do primeiro não saía, por causa da espera entre dois | depois de uma subida completa, a espera é de 0,1 s |
| GT-B01-F9 | P2 | Debaixo de uma argola, a marca prometia um gancho que ficava preso no meio | a marca só aparece com espaço livre sobre a cabeça |
| GT-B01-F10 | P3 | Preso pelo gancho com a gravidade para cima, a dica dizia que a rede tinha segurado | dica própria |
| GT-B01-F11 | P3 | As setas de latão no chão até Launch apareciam pela metade e pretas. Já era assim na T1 | redesenhadas |
| GT-B01-F12 | P3 | Num celular deitado e muito largo, a imagem de entrada não cobria as laterais. Já era assim na T1 | a imagem vai até a borda; visto no simulador do iPhone 14 deitado |

**Corridas que falharam, e por quê.** Às 21:18 começaram duas renderizações do Blender neste PC, que deixaram a placa de vídeo em 100 %. A partir daí os clientes de teste travavam por até 3 s. `GT002LOOP` falhou três vezes: 51/52 pouco antes, só na volta do equipamento depois de renascer; 38/52; e 29/38. `GT001` falhou duas vezes: 29/46 e 44/46. Outra sessão do `GT001` nem começou, porque a fila abriu dois testes ao mesmo tempo. Na mesma hora, a forma curta do `GT001` foi repetida quatro vezes, alternando a corrida nova e a da T1: a guinada no ar deu 67,5 a 67,9 studs/s² nas quatro, então a pose nova não muda o voo, e a única das quatro que falhou (24/26) usava a corrida da T1. No arquivo final as duas suítes passaram inteiras, ainda com uma renderização em andamento. Se algo parecido aparecer num playtest, vale investigar como P1. Uma espera do teste mudou de 5 para 8 s, para caber o prazo que o jogo já dava à aparência do avatar; na corrida que passou foram 2,0 s.

**Em que arquivo cada teste rodou.** `GT001`, `GT002LOOP` e os unitários rodaram no arquivo final. HOOK, FLOW, LIFT, `GT004U` e `GTU01` rodaram no commit `e3d1761`, e o resto no `2b02ee4`. Entre eles e o final só mudaram a capa de entrada em telas largas e o próprio teste de entrega.

## O que não foi testado
| Item | Estado |
|---|---|
| Diversão, clareza e conforto com gente jogando | **NOT RUN**, é o playtest |
| Celular físico, toque, gamepad | **NOT RUN**; só o simulador de telas do Studio |
| Salvamento real, internet real, jogo publicado | **NOT RUN** |
| Mais de dois jogadores | **NOT RUN** |
| Sons do gancho ouvidos por alguém | **NOT RUN**; tocam no jogo, mas o vídeo não tem áudio |

## Voltar atrás
A T1 está intacta: `build/GravityTown-GTB01-T1-preview.zip`, ou o commit `2801f5d`. Para tirar só o gancho, use a chave acima. Para comparar só a corrida, mude o atributo `MotionProfile` de `ReplicatedStorage > GravityLab`, no servidor: `T1` é a anterior, `FLOW` a nova.

## Riscos abertos
Os do [backlog](../BACKLOG.md), seção GT-B01 / T1.5.
