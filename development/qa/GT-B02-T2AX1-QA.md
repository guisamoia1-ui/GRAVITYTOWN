# GT-B02 / T2.A-X.1 — QA do Sensory Polish

**Estado:** implementado e testado no Studio, por roteiro. Nada foi publicado, e nenhum gate externo está aprovado. **Se a cidade ficou bonita, se o cinto é gostoso e se o som agrada, só os criadores podem dizer:** [playtest de 8 a 12 minutos](../GT-B02-T2AX1-PLAYTEST.md).
**Arquivo final:** `build/GravityTown-GTB02-T2AX1-preview.zip`, com um único `.rbxlx` dentro. SHA-256 do lugar: `cf8414b99db3eaacc761881b8bca4dd351b901161b7a4ab1658a0327f281e905`; do ZIP: `3ec90c96821273d7c55d3353037e11ba4ec16d106a18dbf061ee888e5f47549d`. Código: commit `07f6f10`.
**Pedido:** [despacho T2.A-X.1](../../prompts/GT-B02-T2AX1-SENSORY-POLISH.md) · [direção de arte](../../references/GT-B02-T2AX1-SENSORY-ART-DIRECTION.md) · [som e game feel](../../systems/GT-B02-T2AX1-SOUND-GAME-FEEL.md)
**Base:** a T2.A-X, commit `2d3fef7`. O arquivo dela não mudou.
**Ambiente:** 30/12/2026, Windows 11, Roblox Studio, RTX 3060, 16 GB. Até dois jogadores, neste mesmo computador, com outros programas abertos.

**Como ler.** PASS: rodou nesta branch e passou. FAIL: rodou e falhou. NOT RUN: não rodou. BASELINE: passou na T2.A-X e não foi repetido, porque nada daquilo mudou. BASELINE não é PASS.

## O que foi pedido e o que existe
| Pedido | O que há agora | Estado |
|---|---|---|
| Praças com motivo para parar | 13 tipos de ambiente (café, oficina, mercado, correio, viveiro, jardim, terraço de leitura, mirante, oficina de pipas, cais dos cabos, carga, plataforma), montados em 30 praças dos 15 bairros | feito nos cinco distritos; [tabela por bairro](#cobertura-por-bairro) |
| Materiais com relevo | pedra, tijolo, ardósia, madeira, metal, reboco e pano com relevo e brilho próprios, desenhados por código. A qualidade baixa usa o material simples | feito |
| Rocha, plantas, água, céu | rocha com faixas mais discretas e verde na borda; árvores em quatro cores, trepadeiras e canteiros; água que se move; céu pintado, com nuvens | feito |
| Gente com vida | dois de cada cinco moradores têm o que fazer: servem, martelam, contam caixas, leem, cuidam das plantas, conversam | feito em Uptown e nos bairros neutros |
| Gravity Lock Harness | cinto visível em todos, com fivela, carretel, mosquetão e cabo. Prende e solta com a mesma tecla de antes | feito |
| Som | 30 sons, com passos por piso, ambiente e relógio, mais conversas e duas músicas, com painel de volumes | **feito com som provisório.** Gravações originais: **PENDING** |
| Corrida, gancho, pouso e entrega com resposta | poeira, faísca, tremor leve e desligável, som de cada gesto | feito |
| Blender | **não foi usado.** As peças saem do gerador próprio do projeto, em código, que já respeita o orçamento de triângulos | decisão D-T2AX1-01 |
| Downtown | não mudou, como pedido | fora do escopo |

## Testes
| Teste | Resultado |
|---|---|
| Textos (`check-strings`) | PASS. 2.601 textos, nenhum errado |
| Planos dos bairros e redes de caminhos (`check-plan`, `check-walks`, `check-wards`) | PASS. 30 bairros, nenhum problema: todo endereço continua acessível com as peças novas |
| Unitários | PASS, 362 de 362, nas 11 pastas de teste. Inclui o mapa inteiro (14 casos, com as distâncias do guia por todos os bairros) e, novos, som, cinto e câmera |
| `WORLD` HARNESS, o cinto com dois jogadores | PASS, 39/39. Cabo e pose vistos pelo outro jogador, um som por engate, nada preso depois de morrer, cair, sair ou virar a gravidade |
| `WORLD` HOOK, o gancho | PASS, 81/81 |
| `WORLD` FLOW e LIFT, corrida e elevador | PASS, 130/130 |
| `GT001`, física e relógio | PASS, 47/47, duas corridas seguidas. Antes disso houve corridas com falha: veja abaixo |
| `GT005`, salvar e voltar (memória do Studio) | PASS, 35/35, duas corridas |
| `TRIAL`, a prova inicial | PASS, 29/29 |
| `ROUTES` STATION_GLASS, rampa coberta, em DOWN e UP, sem e com equipamento | PASS, 4/4, cerca de 30 s cada; vidro a 100, 100, 100 e 92 % |
| `WARD` Kite Green, o bairro da praça criticada | PASS, 31/31 |
| `GTU06`, licenças, equipamento e cargas | PASS, 106/106 |
| `TOUR`, os 15 bairros a pé, seguindo o guia, com a gravidade virando | PASS, 47/47 em 9 minutos. Memória do jogador: de 3.630 a cerca de 3.920 MB |
| `ENTRY` e `TAPS` | PASS, `ENTRY` 5/5 e `TAPS` 8/8. Primeiro passo em 4,3 s; nenhum toque perdido |
| `GT002ART`, a arte chega inteira | PASS, 35/35 |
| `LINKS`, `DIVIDE`, `CONVERGENCE`, `OPERATION`, `SIDES`, `GT004U`, `GTU01`, `GT002LOOP` | BASELINE: contratos, pagamento, portões e Convergence não mudaram |

**Em que versão cada um rodou.** Nesta mesma versão (`07f6f10`): `HARNESS`, `HOOK`, `ENTRY`, o mapa inteiro, os unitários de câmera e arte, os planos dos bairros e a medição de desempenho. Duas versões antes (`5b04b40`): `GT001` e `TOUR`. Um pouco antes (`8dd57fc` e `527d1e4`): `FLOW` e `LIFT`, `GT005`, `TRIAL`, `GTU06`, `TAPS`, `GT002ART` e os demais unitários. Entre elas só mudaram a ordem de chegada da arte, o forro das galerias e a câmera junto dos pilares. `ROUTES` e `WARD` rodaram durante a etapa e não foram repetidos no fim

**Corridas que falharam, e por quê.**
| Corrida | O que falhou | Causa | Agora |
|---|---|---|---|
| Unitário `Sides`, orçamento de entrada | 29,8 MB antes de a praça aparecer; o limite é 25 | o horizonte entrava na fila antes da praça | corrigido (F10): o horizonte vem depois. O limite não mudou |
| `GT002ART`, 24/29 | quem entrava depois não via a carga, o cinto e o equipamento que os outros já usavam | defeito antigo, da build M | corrigido (F8), e o teste ganhou essa verificação |
| `TOUR`, 46/47 | Tramshed terminou de aparecer 1,0 s depois da chegada | rocha e relevo passavam na frente do bairro seguinte | corrigido (F11) |
| `GT001`, 45/47 | o jogador que entra por último segurou a argola e o servidor não confirmou | o computador estava com 2,3 GB livres e quatro programas do jogo abertos | sem mudança no código, passou 47/47 duas vezes com memória livre. O mesmo par já tinha falhado na T1.5, também com o PC cheio: **risco aberto** |
| `GT001`, 46/47 | um jogador leu subida de 27,6 studs/s em 4 de 275 quadros; no servidor o máximo foi 26,0 | leitura local, conhecida (GT-U07-C1) | não se repetiu nas duas corridas finais |
| `HOOK`, 79/81 | o estado do gancho piscou por um instante nos dois jogadores | mesma falta de memória; destino e servidor concordaram | 81/81 com memória livre |
| `HARNESS`, 38/39 | um som de "não alcança" a mais no primeiro aperto, 0,4 s depois de o teste mudar o jogador de lugar. A argola prendeu | a tela do jogador adivinhou errado por um instante e o servidor corrigiu | a corrida seguinte, na mesma versão, passou 39/39. Fica anotado |
| Tempo de alguns unitários | rodaram junto com o teste pesado do mapa | erro meu de execução | passam sozinhos |

## Visto em jogo, com a câmera do jogador
Um roteiro conduziu o jogador com os comandos de verdade. Não é playtest manual.

| O que | Resultado |
|---|---|
| **Station Glass pelos telhados**, com o gancho, em DOWN | PASS. Da praça ao telhado das casas em dois ganchos, dali ao vidro da Grand Ascent e à crista. O vidro chegou lascado pelos saltos: 224 créditos em vez de 260 |
| Station Glass pelo poço dos cabos, em UP | PASS. Rooflight 23 s depois da virada, vidro a 100 %, 260 créditos |
| Station Glass pela rampa coberta | PASS, no teste `ROUTES` acima |
| Cinto: prender, virar a gravidade, soltar, tentar longe de argola | PASS. O servidor confirma 0,10 s depois da tecla; o clique só toca com a confirmação |
| Som do relógio: aviso aos 10 s, cinco batidas, virada | PASS. Um de cada por fase |
| passos por piso, conversas com legenda, música | PASS pelo registro do jogo. **Ninguém ouviu ainda** |
| Painel de som: seis volumes, silêncio e legendas | PASS no computador. No celular emulado: PASS. Eram letras miúdas (F9); agora são duas colunas. [Captura](gtb02x1/phone-sound-panel.jpg) |

**Vídeo:** 73 segundos de jogo, com o som do próprio jogo: [`2026-12-30_GT-B02-T2AX1_07f6f10_v01_station-square-belt-turn-roofs-delivery.mp4`](../../progress-videos/2026-12-30_GT-B02-T2AX1_07f6f10_v01_station-square-belt-turn-roofs-delivery.mp4). [Registro](../PROGRESS_VIDEO_LOG.md).

## Números
Mesmo trajeto fixo, mesma câmera, mesmo computador, nas duas versões, depois de a cidade carregar.

Segunda volta de cada qualidade, com tudo já carregado. Tela de 1914 × 764.

| | T2.A-X, alta | **Agora, alta** | T2.A-X, baixa | **Agora, baixa** |
|---|---|---|---|---|
| Quadro típico (p50) | 16,7 ms | **16,7 ms** | 16,7 ms | **16,7 ms** |
| p95 | 18,1 ms | **18,2 ms** (+0,6 %) | 18,1 ms | **18,2 ms** (+0,6 %) |
| p99 | 19,2 ms | **19,2 ms** | 19,0 ms | **19,1 ms** |
| Pior quadro | 46 ms | **40 ms** | 43 ms | **22 ms** |
| Triângulos, típico / máximo | 488 mil / 686 mil | **451 mil / 655 mil** | 359 mil / 611 mil | **286 mil / 606 mil** |
| Chamadas de desenho, típico / máximo | 252 / 359 | **280 / 496** | 211 / 331 | **223 / 454** |
| Memória | 4.556 MB | **4.626 MB** | 4.560 MB | **4.699 MB** |

| Entrada no jogo | T2.A-X | **Agora** |
|---|---|---|
| Primeiro passo | 5,6 s | **4,3 s** |
| Praça desenhada | 15,0 s | **12,3 s** |
| Recebido pela rede até aí | 46,1 MB | **49,0 MB** |

O limite pedido era p95 até 10 % pior; ficou em 0,6 %. **Piorou:** as chamadas de desenho no ponto mais cheio subiram 37 a 38 %, por causa dos materiais e ambientes novos, e a memória subiu 2 a 3 %. Neste PC não custou quadros; num celular fraco pode custar. Na primeira volta, com a cidade ainda chegando, houve um engasgo isolado de 156 ms na versão nova e de 53 ms na anterior.

O jogo está travado em 60 quadros por segundo, então "sem diferença" quer dizer abaixo desse teto. O desenho foi medido neste PC e não diz nada sobre um celular.

## Cobertura por bairro
"Ambientes" são os conjuntos novos. "Hero" é o destino principal do distrito. Todos os bairros receberam materiais, plantas, água, luz, gente e som.

| Distrito | Bairro | Ambientes novos | Estado |
|---|---|---|---|
| Old Uptown | **Millrace, hero:** Station Square | café, correio, plataforma, jardim, mercado, oficina, mirante; fonte e viaduto de pedra | completo |
| | Tanner's Steps | oficina de couro, cafés, mercado, jardim, correio, mirante | completo |
| | Tramshed | plataforma, mercado, jardim, mirante | completo |
| | Clockgate | **parcial:** materiais, som, gente e plantas. O desenho do quarteirão é o da T1.5 | parcial |
| Upper District | **Kite Green, hero:** a praça do seu print e a Wind House | café, oficina das pipas, oficina, moinhos com uso | completo |
| | Roofline | café, mercado, mirante, jardim; Rooflight Station | completo |
| | Chimney Row | oficina, café, correio, carga, mirante | completo |
| Hanging Gardens | **Waterstair, hero:** a escadaria de água | café, jardins, mirante, viveiro, cascatas | completo |
| | Glasshouse Terraces | viveiros, café, jardins | completo |
| | Apothecary Walk | viveiro, jardins, café, mercado, mirantes | completo |
| Cloud Harbor | **Long Pier, hero:** o cais | cais dos cabos, café, carga, mercado, mirante | completo |
| | Riggers' Rest | mastro com guinchos, mercado, café, pipas, mirante | completo |
| | Bonded Stores | guindaste e carga, correio, café | completo |
| Sky Capital | **White Stairs, hero:** a Grand White Stair | terraços de leitura, correio, jardim formal, café | completo |
| | Archive Hill | terraços de leitura, jardins, mirante | completo |
| | Observatory Quay | correio, café, carga, jardim formal, mirante | completo |

"Completo" quer dizer que o pedido foi construído e que nenhuma praça ficou sem uso. **Não quer dizer aprovado.** Os três bairros neutros receberam só materiais, som e gente. Downtown não mudou.

## Antes e depois, com a mesma câmera
| Antes, T2.A-X | Agora |
|---|---|
| ![Kite Green antes](gtb02x1/before-kite-square.jpg) | ![Kite Green agora](gtb02x1/after-kite-square.jpg) |
| Upper District: Kite Green, a praça criticada | |
| ![Station Square antes](gtb02x1/before-station-square.jpg) | ![Station Square agora](gtb02x1/after-station-square.jpg) |
| Old Uptown: Station Square | |
| ![Waterstair antes](gtb02x1/before-water-basin.jpg) | ![Waterstair agora](gtb02x1/after-water-basin.jpg) |
| Hanging Gardens: Waterstair | |
| ![Long Pier antes](gtb02x1/before-harbor-quay.jpg) | ![Long Pier agora](gtb02x1/after-harbor-quay.jpg) |
| Cloud Harbor: Long Pier | |
| ![White Stairs antes](gtb02x1/before-white-square.jpg) | ![White Stairs agora](gtb02x1/after-white-square.jpg) |
| Sky Capital: White Stairs | |
| ![A rocha antes](gtb02x1/before-rock-below.jpg) | ![A rocha agora](gtb02x1/after-rock-below.jpg) |
| A ilha vista de baixo | |
| ![Wind House antes](gtb02x1/before-wind-house.jpg) | ![Wind House agora](gtb02x1/after-wind-house.jpg) |
| Wind House | |
| ![Kite Green do alto, antes](gtb02x1/before-kite-above.jpg) | ![Kite Green do alto, agora](gtb02x1/after-kite-above.jpg) |
| Kite Green, do alto | |

## Comparação com as pranchas
Pranchas abertas de novo: WORLD-04, WORLD-01, FLOW-02, HUD-03, e as duas capturas do criador.

| Na prancha | No jogo | Distância que resta |
|---|---|---|
| WORLD-04 A: passeio com grade, hortênsias em vasos de pedra, trepadeiras, lampiões, praça com fonte | Station Square e os jardins têm tudo isso | os prédios ainda se repetem mais que na pintura, e as folhas são mais simples |
| WORLD-04 B: rocha facetada com verde, porta em arco, doca com caixas e guindaste | Bonded Stores, Long Pier e o lado de baixo de Millrace | a rocha tem menos recorte |
| WORLD-04 C: rua de lojas, toldos listrados, lousa, canteiros, calçada com ralo | cafés, mercados e ruas cobertas nos cinco distritos | poucas lojas abrem por dentro |
| FLOW-02: cinto de couro, argola de latão na corrente, poeira na corrida, balcão com carimbo | cinto, cabo, poeira e carimbo no jogo | a mão do Roblox não fecha em volta do mosquetão |
| HUD-03: placas com brasão, letras grandes | os painéis cresceram em telas grandes | sem mudança de desenho nesta etapa |

## Som: o que existe e o que falta
| Grupo | No jogo agora | Gravação original |
|---|---|---|
| Efeitos: cinto, gancho, passos, carga, relógio | 30 sons, feitos no próprio jogo com os sons curtos que todo Roblox já traz, recortados e afinados. Medidos de −44 a −9 dB | 20 pedidos na fila, **PENDING** |
| Conversas de moradores | 12 falas com a voz sintética do Roblox e legenda. Uma delas não carregou no teste | 12 falas na fila, **PENDING** |
| Música | composta para o projeto e tocada pelo código, nota por nota: uma peça para a cidade e outra para quando a gravidade puxa ao ar livre | 4 pedidos na fila, **PENDING** |

A fila completa, com os textos de geração, está em [`assets/audio/MANIFEST.json`](../../assets/audio/MANIFEST.json). **Nada foi gerado no ElevenLabs, comprado, baixado ou enviado ao Roblox**, porque isso gasta créditos ou publica arquivos e precisa da autorização de vocês. Não há nenhum ID inventado.

Eu não consigo ouvir. Medi volume e contei quando cada som toca, mas **o ouvido é o de vocês**.

## Defeitos achados e corrigidos
| ID | Gravidade | O que acontecia | Conserto |
|---|---|---|---|
| GT-B02X-F1 | P2 | Quem morresse preso numa argola continuava preso para o servidor | solta na hora da morte |
| GT-B02X-F2 | P3 | A seta do guia cortava a quina de uma casa em 7 de 1.000.474 pontos (era o GT-B02-W5) | a rede de caminhos contorna a quina. As mesmas 1.000.474 amostras agora dão zero |
| GT-B02X-F3 | P2 | Montar um bairro travava a tela por 86 a 124 ms | a montagem e a retirada são feitas em fatias |
| GT-B02X-F4 | P3 | Letras pequenas em telas grandes | os painéis crescem com a tela |
| GT-B02X-F5 | P3 | O recibo cortava a condição do vidro, justamente o que explicava o desconto | o que mudou o pagamento vem primeiro |
| GT-B02X-F6 | P3 | Colunas e vasos pareciam riscados, e a pedra clara parecia lata ondulada | textura no tamanho real; outra base para a rocha clara |
| GT-B02X-F7 | P3 | Paredes laterais das casas eram lisas e vazias | rodapé, faixa de pedra e janelas |
| GT-B02X-F8 | P2 | Quem entrava depois não via a carga, o cinto e o equipamento que os outros já usavam. Existia desde a build M | tudo que já está no mundo é vestido na entrada |
| GT-B02X-F9 | P3 | Painel de som ilegível no celular | duas colunas em telas baixas |
| GT-B02X-F10 | P3 | A entrada baixava 29,8 MB antes de mostrar a praça | o horizonte vem depois da praça |
| GT-B02X-F11 | P3 | O bairro seguinte podia aparecer um segundo depois de o jogador chegar | ele passa na frente de rocha e relevo |
| GT-B02X-F12 | P3 | O teto das galerias, que vira chão quando a gravidade puxa, era um plano liso | forro de tábuas com molduras de pedra |
| GT-B02X-F13 | P3 | Ao lado de uma galeria, a câmera podia parar dentro de um pilar e um bloco bege cobria meia tela | a câmera nunca fica dentro de um pilar; 821 pilares testados de oito lados |

## O que não foi testado
| Item | Estado |
|---|---|
| Beleza, prazer do cinto, qualidade do som, com gente jogando | **NOT RUN**, é o playtest |
| Celular físico, toque, controle | **NOT RUN**; só o simulador de telas do Studio |
| Salvamento real, internet real, jogo publicado, envio de áudio | **NOT RUN** |
| Mais de dois jogadores | **NOT RUN** |
| Opção "reduzir movimento" do Roblox | **NOT RUN**. O código a respeita, mas um roteiro não consegue ligá-la |
| Avatar R6 | PASS: cinto no lugar e engate funcionando. [Captura](gtb02x1/harness-r6.jpg) |

## Voltar atrás
A T2.A-X está intacta: `build/GravityTown-GTB02-T2AX-preview.zip`, ou o commit `2d3fef7`.

## Riscos abertos
Os do [backlog](../BACKLOG.md), seção GT-B02 / T2.A-X.1.
