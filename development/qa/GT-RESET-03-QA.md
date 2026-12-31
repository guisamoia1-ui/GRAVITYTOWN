# GT-RESET-03 — QA da Ilha Viva

**Estado:** candidata local completa, testada no Studio por roteiro. Nada foi publicado e nenhum gate externo está aprovado. **Arte e diversão ainda não foram julgadas por ninguém:** isso é do [playtest de 15 a 25 minutos](../GT-RESET-03-PLAYTEST.md).
**Arquivo final:** `build/GravityTown-GTRESET03-preview.zip`, com um único `.rbxlx` dentro. SHA-256 do lugar: `fe7735c65dd35b4e2d8f76202f862814b9575421c575a40c6776aa07c66e6b90`; do ZIP: `6be132983e991e7b20e71085709bd6576f9c71e4faf38b1b90393c58041a6913`. Código: commit `c004c42`.
**Referências:** o documento e as pranchas da branch `feature/gt-reset-03-living-island-direction` (commit `565e3cc`), abertos em tamanho cheio, mais as dez pranchas do atlas. A branch de direção não foi mesclada, como ela pede.
**Base:** GT-RESET-02, commit `9188e20`. O arquivo dela não mudou.
**Ambiente:** 31/12/2026, Windows 11, Roblox Studio, RTX 3060, 16 GB. Até dois jogadores, neste mesmo computador.

**Como ler.** PASS: rodou e fez o esperado. PARTIAL: existe, e falta o que a linha diz. FAIL: rodou e falhou. NOT RUN: não rodou.

## Critério de aceite do documento
| Pedido | Resultado | Prova e diferença |
|---|---|---|
| Ilha grande, reconhecível pelas pranchas | PARTIAL | [panorama](gtreset03/01-panorama-alta.jpg) e [prancha ao lado do jogo](gtreset03/00-prancha-e-jogo.jpg). São três massas com vazio e poucas ligações. A cidade ainda é mais plana que a pintura, e tem menos flores no primeiro plano |
| Coração icônico | PASS na composição | maior, mais alto e com o feixe visível da [chegada](gtreset03/03-chegada.jpg) |
| Horizonte sempre presente, também em gráfico baixo | PASS | [mesmo ponto no gráfico baixo](gtreset03/02-panorama-baixa.jpg): mesmos marcos, mesma silhueta |
| Instituto vazio, e o treino monta só o que precisa | PASS | [vazio](gtreset03/04-instituto-vazio.jpg) · [com o Flight preparado](gtreset03/05-instituto-em-treino.jpg). Cada pessoa vê só o seu |
| Trocar de treino, sair, não atrapalhar os outros | PASS | `LIVING`, 31 de 31, com dois jogadores |
| Agente com identidade | PASS na roupa e na função | [Vesper](gtreset03/06-agente.jpg) e o [painel das provas](gtreset03/07-painel.jpg). O corpo é o do Roblox, mais simples que a pintura |
| Um ciclo de descoberta | PASS | a [galeria sob a praça](gtreset03/08-galeria-inferior.jpg) e o [mapa antigo](gtreset03/09-mapa-antigo.jpg), ida e volta a pé. PARTIAL contra a prancha LOWER FACE: é uma galeria, não um bairro inteiro de arcos |
| Uma rota vertical | PASS | [corrida dos telhados](gtreset03/10-telhados.jpg), com gancho, salto e dash |
| Encontro que já existia | PASS | guardião vencido por dois jogadores em 33 s (`PARTY`) |
| Evento público, só e em grupo | PASS | [Pulso Orbital](gtreset03/11-pulso-orbital.jpg): vencido por uma pessoa em 43 s e por duas no filme. Com 3 ou 4: NOT RUN |
| Exploration Index | PASS | aba do mesmo painel, 29 registros; quem anota é o servidor |
| Desempenho comparável | PASS neste computador | tabela abaixo. Celular: NOT RUN |

As fotos são do jogo, sem edição de cor. A folha de comparação só recorta e põe lado a lado.

**Filme:** [3 min 19 s, uma tomada só](../../progress-videos/2026-12-31_GT-RESET-03_c004c42_v01_living-island.mp4): chegada, galeria, Instituto vazio, duas provas, estrada e Pulso em dupla. Quem joga é um roteiro. O que foi preparado para filmar está no [registro](../PROGRESS_VIDEO_LOG.md).

## Testes
| Teste | Versão | Resultado |
|---|---|---|
| Unitários, doze grupos | arquivo final | **385 de 386**, com 34 SKIPPED |
| Ilha viva, 2 jogadores (`LIVING`) | arquivo final | PASS, 31 de 31 |
| Equipe e guardião, 2 jogadores (`PARTY`) | arquivo final | PASS, 34 de 34 |
| Salvar e voltar, 2 jogadores (`RETURN`) | arquivo final | PASS, 23 de 23, na memória do Studio |
| Entrada, 1 jogador (`ENTRY`) | arquivo final | PASS, 5 de 5; nenhum toque perdido em 56 |
| Pulso Orbital, uma pessoa | `af9cfe8`, com a porta de testes | PASS, três âncoras em 43 s, sem sair do convés |
| Pulso Orbital, duas pessoas; Flight Trial; Trial of Vectors | final, com o roteiro do filme | PASS. Vencido; ouro em 7,3 s; ouro em 31,8 s |
| Física e relógio, 2 jogadores (`GT001`) | `a9912f5` | PASS, 47 de 47 |
| Primeira Ascensão, sete passos; prova do gancho; quedas nos vazios novos; arcos da baía de ponta a ponta | versões de trabalho do mesmo dia | PASS. Quem cai volta em cerca de 4 a 5 s; na galeria, com a gravidade para cima, 16 s |
| Painel em tela de telefone, em pé e deitada | `a9912f5`, emulado | PASS na leitura. Não é um telefone |
| Textos e planta dos 17 bairros (`check-strings`, `check-wards`) | final | PASS, 2.929 textos, nenhum problema |

**A falha que fica**, nos unitários, é a mesma da GT-RESET-01: `Wards_Test`, "nenhum bairro paga muito mais por minuto". As entregas curtas pagam demais desde a GT-RESET-01. Preço é [decisão de vocês](../OPEN_DESIGN_QUESTIONS.md), e o teste não foi afrouxado. Os SKIPPED dependem de Downtown, The Divide ou do quarteirão antigo.
**Uma rodada anulada:** na primeira passada pelo arquivo final, o Studio abriu duas sessões de teste ao mesmo tempo, com cinco janelas neste computador. `PARTY` voltou sem resposta e `RETURN` com 3 falhas. Repetidas uma de cada vez, sem mais nada aberto, as duas passaram inteiras; são os números da tabela.
**Um resultado que variou:** numa rodada de `ENTRY` da versão anterior, com a janela do Studio presa em 15 quadros por segundo, um toque de 50 ms se perdeu (4 de 5). Nas outras quatro rodadas do dia, nenhum.

## Desempenho
As duas versões foram medidas no mesmo dia, com o mesmo roteiro: corpo e câmera correndo juntos, tela de 1914 × 764. A medida é do commit `a9912f5`. Os dois consertos seguintes mudam o sinal de uma conta e a transparência de uma seta.

| | GT-RESET-02, alta | **Agora, alta** | GT-RESET-02, baixa | **Agora, baixa** |
|---|---:|---:|---:|---:|
| Leste, p95 do quadro | 18,4 ms | **19,7 ms** | 18,3 ms | **19,0 ms** |
| Leste, p99 · pior | 20,9 · 31,2 ms | **24,8 · 51,1 ms** | 20,4 · 40,6 ms | **23,7 · 45,5 ms** |
| Leste, triângulos, típico · máximo | 599 · 1.220 mil | **445 · 924 mil** | 487 · 1.001 mil | **382 · 869 mil** |
| Leste, chamadas de desenho | 402 · 795 | **372 · 713** | 307 · 656 | **288 · 669** |
| Leste, triângulos de sombra | 1.311 · 3.534 mil | **1.162 · 2.477 mil** | — | — |
| Oeste, p95 do quadro | 18,5 ms | **18,7 ms** | 18,8 ms | **18,6 ms** |
| Oeste, triângulos, típico · máximo | 388 · 1.032 mil | **308 · 777 mil** | 361 · 941 mil | **295 · 713 mil** |

**O que melhorou:** 20 a 26 % menos triângulos na alta, com mais coisa na ilha. As formas de longe ficaram mais leves e a silhueta continua.
**O que não melhorou:** o tempo de quadro. Neste computador a placa não era o limite, e o p99 e o pior quadro do lado leste ficaram um pouco **maiores**. O ganho de triângulos só vai aparecer em aparelho fraco, e isso é NOT RUN.
**Memória:** estável entre voltas, cerca de 100 a 350 MB acima da anterior. A lista de peças do motor cresce uns 9 MB por volta e desce parada; na versão anterior já crescia uns 7 MB.

| Entrada | GT-RESET-02, medida de novo hoje | **Agora** |
|---|---:|---:|
| Primeiro passo | 3,9 s | **4,1 a 4,4 s** |
| Pior engasgo enquanto carrega, antes de ter controle | 1,91 s | **1,89 a 2,52 s**, em quatro medidas |
| Pior quadro depois | — | **0,16 a 0,22 s** |
| Resposta ao comando, no meio e no pior caso | 33 · 161 ms | **33 · 109 ms** |
| Arte recebida nos primeiros 40 s | não medido (35,9 MB na GT-RESET-01) | **53 a 66 MB** |

Na rodada do arquivo final, a janela do Studio ficou presa em 15 quadros por segundo; o pior quadro e a resposta vêm da rodada anterior.

**O engasgo do segundo 2 continua, e não melhorou.** O relatório da GT-RESET-02 dizia 0,76 a 0,79 s; medida hoje, do mesmo jeito, ela deu 1,91 s. Fica como pendência P1.

## Defeitos achados e corrigidos
| ID | O que era |
|---|---|
| GT-RESET3-F1 | **com a gravidade para cima dentro de um campo próprio, esquerda e direita estavam trocadas.** Existia desde a GT-RESET-01, no teto da prova de vetores. Achado ao rever o filme: os dois avatares andavam para fora do Pulso. Agora há um teste para isso |
| GT-RESET3-F4 | no teto da prova de vetores, a câmera entrava numa seta e a tela ficava tapada por 3 segundos. Também achado no filme. A seta perto da câmera agora some |
| GT-RESET3-F2 | o mapa antigo da galeria não tinha ação própria, e a tecla servia ao balcão de cima |
| GT-RESET3-F3 | o painel das provas cortava texto no telefone em pé |

Os dois primeiros só apareceram porque o filme foi revisto quadro a quadro. As fotos são do commit `a9912f5`, dois consertos antes; nenhuma mostra o que eles mudam.

## Desvios do documento, com motivo
| Pedido ou ideia | O que foi feito | Motivo |
|---|---|---|
| três massas separadas | separadas por vazio, com cinco ligações largas | separar de todo cortaria caminhos a pé que bairros e contratos usam |
| galeria perto do Instituto ou da ruína | sob a Orbit Square | é onde todo mundo passa, e a rocha dá altura para o vão |
| recompensa das descobertas | só registro e título | o documento pede não inventar créditos sem aprovação |
| modos extras de treino | só escritos, como PROPOSED | não havia número nem prêmio aprovados |

## O que não foi testado
- Nenhuma pessoa jogou. Se a ilha encanta, se o Pulso diverte, se o salto da galeria é justo: NOT RUN.
- Celular de verdade, controle, outro computador, internet de verdade.
- Grupo de 3 ou 4 pessoas, na luta e no Pulso.
- Salvamento real do Roblox.
- Som, por ouvido humano. Nenhum som novo foi criado; o Pulso usa os que já existiam.
- Mirar o gancho em todas as 21 praças: feito na GT-RESET-02, não repetido aqui.
- Desempenho com luta, evento e muita gente na mesma cena, medido à parte.

## Limites que ficam
| Limite | Nível |
|---|---|
| Engasgo de cerca de 2 s no segundo 2 da entrada | P1 antes de publicar |
| Celular nunca medido | P1 antes de publicar |
| Bonded Stores, Tramshed e Riggers' Rest não têm atividade própria | P2 |
| O navio do porto continua sendo casco com balão, diferente da prancha | P2 |
| Dentro do Instituto, o fundo do vazio tem rocha e grama; na prancha são nuvens | P2 |
| Na galeria, a placa do lugar ainda diz "White Stairs" | P3 |
| Câmera passa por trás de colunas e copas | P3 |

## Arquivos tocados
169 arquivos desde a GT-RESET-02, nenhum apagado do histórico.

| Onde | O quê |
|---|---|
| `src/gt002/art` | planta da ilha, catálogo, horizonte |
| `tools/art`, `tools/blender`, `tools/build-*.ps1` | geração da ilha, dos agentes, das galerias e das formas de longe |
| `assets/gravity-town/models`, `assets/uptown/materials` | 107 modelos e 3 materiais, todos feitos aqui |
| `src/gt002/shared` | `SessionPlan`, `PulseRules`, `ExplorationRules` (novos), `TrainingRules`, `AscensionRules`, textos, Instituto |
| `src/gt002/server/Adventure` | `Discovery`, `OrbitalPulse` (novos), `Training`, início |
| `src/gt002/client`, `src/client/FieldGauge` | `SessionModules`, `PulseLook` (novos), HUD, painel, mapa, moradores, Coração, câmera |
| `src/shared/SideGravity.luau` | o conserto do comando no teto |
| `town.project.json` | luz |
| `tests/gtreset` | casos novos e a suíte `LIVING` |

## Voltar atrás
A GT-RESET-02 está intacta em `build/GravityTown-GTRESET02-preview.zip`. `main` não foi tocada.
