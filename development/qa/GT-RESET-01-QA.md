# GT-RESET-01 — QA do Gravity First

**Estado:** implementado e testado no Studio, por roteiro. Nada foi publicado, e nenhum gate externo está aprovado. **Se a ilha ficou bonita, se voar é gostoso e se o começo prende, só os criadores podem dizer:** [playtest de 15 a 20 minutos](../GT-RESET-01-PLAYTEST.md).
**Arquivo final:** `build/GravityTown-GTRESET01-preview.zip`, com um único `.rbxlx` dentro. SHA-256 do lugar: `ec722aaedb24579f126fd5da6e46363ece9e2d686e11bbe17046e7bcf0b51991`; do ZIP: `f352131d5ec909530e7bdc018aed05e5ccf39d6d4ed7975393176479f6f6ba37`. Código: commit `2aa8af8`.
**Pedido:** [despacho GT-RESET-01](../../prompts/GT-RESET-01-GRAVITY-FIRST-FULL-ISLAND.md) · [party e prontidão](../../systems/GT-DPLAY11-PARTY-READINESS.md) · [identidade das ilhas](../../world/GT-RESET01-ISLAND-IDENTITY.md)
**Base:** commit `6981f1c`, sobre a T2.A-X.1. O arquivo dela não mudou.
**Ambiente:** 30 e 31/12/2026, Windows 11, Roblox Studio, RTX 3060, 16 GB. Até dois jogadores, neste mesmo computador, com outros programas abertos.

**Como ler.** PASS: rodou nesta branch e passou. FAIL: rodou e falhou. NOT RUN: não rodou. SKIPPED: o teste depende de uma parte que não está nesta ilha. NOT RUN e SKIPPED não são PASS.

## O que foi pedido e o que existe
| Pedido | O que há agora | Estado |
|---|---|---|
| **A.** Ilha inteira reconstruída | uma ilha contínua em meia-lua, 17 bairros, 21 praças, 27 ruas, 110 studs entre a praça mais baixa e a mais alta. [Cobertura de cada zona](../../world/GT-RESET01-GRAVITY-TOWN-COVERAGE.md) | feito |
| Espiral no horizonte | seis silhuetas distintas, subindo | feito, não acessíveis |
| Moradores e fauna | 88 moradores com destinos, que correm para um abrigo; pombas e gaivotas | feito |
| **B.** Primeira Ascensão | sete passos: subida, dash, gancho, rota, criatura, resgate, provas | feito |
| Instituto | átrio com três galerias, torre vertical, cubo de seis faces, terraço | feito |
| Treino que exige domínio | duas provas com medalha; domínio só com três voltas limpas | feito |
| Orbit Stabilizer | conquista da Flight Trial | feito. A sensação dele no ar não foi testada: NOT RUN |
| **C.** Gravity Party e Gravity Index | convite, líder, saída; três eixos reais; prontidão contra um guardião de verdade, de 1 a 4 pessoas | feito. **3 e 4 pessoas só pelas regras** |
| Som e painel | sino, distorção na virada, vento, dash, anéis, criaturas, conquista; painel com gravidade atual, próxima e tempo | feito com **som provisório** |
| **D.** Uma candidata, testes, vídeo, fotos | este arquivo, 88 s de vídeo, comparação abaixo | feito |

## Testes
| Teste | Resultado |
|---|---|
| Textos (`check-strings`) | PASS. 2.811 textos, nenhum errado |
| Plano da ilha (17 bairros) e varredura das ruas | PASS. 17 de 17; 18.359 pontos no chão, nenhum buraco |
| Unitários | **341 de 343**, com 33 SKIPPED. As duas falhas estão explicadas abaixo; uma foi corrigida |
| Mapa inteiro (`World_Test`) | PASS, 13 de 13, 1 SKIPPED |
| `GT001`, física e relógio, no laboratório | PASS, 47 de 47 |
| `ENTRY`, a entrada no jogo, 1 jogador | PASS, 5 de 5. Nenhum toque perdido em 48 |
| `PARTY`, 2 jogadores | PASS, 34 de 34: convidar, recusar, expirar, entrar, passar a liderança, morrer, voltar, sair; índice atualizado; luta em dupla, um recibo para cada |
| `RETURN`, salvar e voltar, 2 jogadores | PASS, 23 de 23, na memória do Studio |
| Gancho em 26 lugares da cidade | PASS. 33 tiros: 19 aceitos e pousados, 14 recusados por haver parede, sem mover ninguém |
| Subida em lugar aberto na virada, e resgate | PASS em três pontos |
| Argola segurando durante a virada | PASS |
| Aves: pousam, fogem de gente, sobem 7 s antes da virada | PASS |
| Arquivo entregue: extraído do ZIP, aberto e jogado | PASS. Hash igual, registro sem erros |

**Em que versão cada um rodou.** No arquivo entregue (`2aa8af8`): textos, os unitários de movimento e da aventura (135), aves, abertura e registro. Em `7fe8ee1` e `5892329`: os demais. Depois deles só mudaram três coisas: beiradas baixas do gancho, a aparência dos monumentos de longe e as aves.

**As falhas.**
| Teste | O que falhou | Situação |
|---|---|---|
| `Wards_Test`, "nenhum bairro paga muito mais por minuto" | entregas curtas pagam até 721 créditos por minuto; as livres, cerca de 299. As distâncias mudaram com a ilha, os preços não | **FAIL, em aberto.** Preço é decisão de vocês: [pergunta 1](../OPEN_DESIGN_QUESTIONS.md). O teste não foi afrouxado |
| `GTU07`, modelo sem uso | uma peça antiga ficou na lista de arte | corrigido, e o teste passou |

**SKIPPED, por dependerem de Downtown, The Divide ou do quarteirão antigo:** elevador, resgate de carga, operações, Convergence, prova dos três trabalhos, roteiro dos 15 bairros, e as rotas de entrega antigas. Também NOT RUN aqui: a integração do `GT005` com coordenadas fixas; o `RETURN` e os 41 unitários cobrem a mesma regra.

## Visto em jogo, com os comandos de verdade
Um roteiro conduziu os jogadores. **Não é playtest manual**, e os tempos não são os de quem joga pela primeira vez.

| O que | Resultado |
|---|---|
| Primeira subida | PASS, 15 s depois de entrar na praça |
| Três anéis com dash | PASS, 7,4 s |
| Prova do gancho no átrio | PASS, três puxadas, 20,5 s |
| Rota pelo Cliff Walk | PASS, 16,4 s |
| Criatura · resgate | PASS, 4,8 s · 11,8 s |
| Trial of Vectors | PASS, 18,5 s, prata |
| Guardião sozinho | PASS, vencido em 70,8 s |
| Guardião em dupla | PASS, cerca de 51 s; uma pessoa caiu e foi erguida |
| Celular emulado, em pé e deitado | PASS para leitura e botões. **Não é um celular** |

**Vídeo:** 88 segundos, com o som do jogo: [`2026-12-31_GT-RESET-01_0074a2d_v01_first-ascension-island-institute-party.mp4`](../../progress-videos/2026-12-31_GT-RESET-01_0074a2d_v01_first-ascension-island-institute-party.mp4). [Registro](../PROGRESS_VIDEO_LOG.md). Foi gravado um commit antes das aves.

## Números
A ilha é outra, então o trajeto é **equivalente, não idêntico**. Mesmo computador, tela de 1914 × 764.

### Câmera percorrendo a cidade, sem outra carga na placa
Segunda volta. Versão `7fe8ee1`.

| | T2.A-X.1, alta | **Agora, alta** | T2.A-X.1, baixa | **Agora, baixa** |
|---|---|---|---|---|
| Quadro típico (p50) | 16,7 ms | **16,7 ms** | 16,7 ms | **16,7 ms** |
| p95 | 18,2 ms | **18,3 ms** | 18,2 ms | **18,2 ms** |
| p99 | 19,2 ms | **20,2 ms** | 19,1 ms | **19,5 ms** |
| Pior quadro | 40 ms | **38 ms** | 22 ms | **43 ms** |

Nas primeiras voltas, com a cidade ainda chegando, os piores quadros foram de 52 a 78 ms.

**Essa medição tem um defeito meu:** só a câmera andava, e o corpo ficava parado. Parte da arte de perto não carregava. Por isso refiz as duas versões com o corpo correndo junto:

### Corpo e câmera juntos, a 36 studs/s
Nesta hora uma renderização do Blender ocupava de 80 a 90 % da placa de vídeo, nas duas medições.

| Alta, segunda volta | T2.A-X.1 | **Agora** | Diferença |
|---|---:|---:|---|
| p50 / p95 | 16,3 / 21,0 ms | **16,5 / 20,9 ms** | igual |
| p99 / pior | 40,3 / 63,6 ms | **38,8 / 94,4 ms** | contaminado pela renderização |
| Triângulos, típico | 468 mil | **406 mil** | −14 % |
| Triângulos, máximo | 676 mil | **807 mil** | **+19 %** |
| Chamadas de desenho, típico | 290 | **398** | **+37 %** |
| Chamadas de desenho, máximo | 547 | **958** | **+75 %** |
| Memória | 5.203 a 5.231 MB | **3.555 a 3.650 MB** | **−31 %** |

Os quadros longos vinham a cada 0,3 s exatos, com o jogo gastando de 4 a 10 ms de processador e de 2 a 6 ms de placa: era a renderização, e as duas versões sofriam igual. **Medir com a placa livre e o corpo andando: NOT RUN.**

**O que piorou:** há mais chamadas de desenho, porque se vê a ilha inteira de quase todo lugar. Neste PC não custou quadros. **Num celular fraco pode custar, e isso é o maior risco de desempenho desta versão.**

### Entrada no jogo
| | T2.A-X.1 | **Agora** |
|---|---|---|
| Primeiro passo | 4,3 s | **4,9 s** |
| Praça desenhada | 12,3 s | **5,1 s** |
| Recebido pela rede | 49,0 MB até a praça | **35,9 MB nos primeiros 40 s** |
| Resposta aos comandos | — | 48 ms na média, 110 ms no pior caso |
| Tamanho do lugar | 124,1 MB | **61,2 MB** |

**Não escondo:** entre o segundo e o terceiro segundos, enquanto a praça carrega, houve dois engasgos, de **2,07 s** e **0,65 s**. O limite de 25 MB até a primeira praça **não está provado**: só medi o total de 40 s.

As aves não mudaram os números de forma que se possa medir.

## Antes e depois
| Antes, T2.A-X.1 | Agora |
|---|---|
| ![Uptown antes](gtb02/city-above.jpg) | ![A ilha agora](gtreset01/island-whole.jpg) |
| A cidade de longe: ilhotas ligadas por viadutos | Uma ilha só, com o Instituto à direita |
| ![A praça antes](gtb02x1/after-station-square.jpg) | ![A chegada agora](gtreset01/first-square.jpg) |
| A primeira praça | A chegada, com o núcleo e a espiral |
| ![Grand Ascent antes](gtb02/grand-ascent.jpg) | ![Grand Ascent agora](gtreset01/grand-ascent.jpg) |
| Grand Ascent | |
| ![Jardins antes](gtb02x1/after-water-basin.jpg) | ![Palácio, lago e montanha agora](gtreset01/roofs-palace-lake.jpg) |
| Os jardins da água | Telhados, palácio e montanha |
| ![Porto antes](gtb02x1/after-harbor-quay.jpg) | ![Porto agora](gtreset01/harbor.jpg) |
| O porto | |
| não existia | ![Instituto por fora](gtreset01/institute.jpg) |
| não existia | ![Átrio do Instituto](gtreset01/institute-atrium.jpg) |
| não existia | ![Ruínas do cabo oeste](gtreset01/ruins.jpg) |

Mais fotos: [gravidade para cima, preso na argola](gtreset01/gravity-up-ring.jpg) · [prova de vetores](gtreset01/vectors.jpg) · [equipe e prontidão](gtreset01/readiness.jpg) · [pombas](gtreset01/doves.jpg).

## Comparação com as pranchas
As quatro foram abertas de novo, ao lado das fotos.

| Na prancha | No jogo | Distância que resta |
|---|---|---|
| DPLAY04: cidade em meia-lua em volta de um núcleo de luz, ruas brancas, penhascos com água caindo | forma da ilha, núcleo com anéis, ruas claras, rios que caem da borda | a pintura tem muito mais flores, musgo e variação na rocha. As árvores são mais simples |
| DPLAY08: praça redonda com fonte orbital, marfim e verde-água, espiral de ilhas subindo | praça da fonte, a mesma paleta, seis silhuetas em espiral | **as ilhas do horizonte são pálidas e quase sem verde.** As casas se repetem |
| DPLAY10: salão colossal, esfera suspensa, estandartes, galerias, gente andando no teto | esfera, estandartes, três galerias, setas no teto, plantas pendentes | o salão da prancha se abre para as nuvens; o nosso é fechado, com janelas. O mármore tem menos veios |
| DPLAY09: cartões ilustrados, com retrato, três barras e aviso | retrato, índice, três eixos com a marca do que se pede, conselho | **não há ilustração pintada.** O cartão "achar, resgatar, voltar" virou guia na tela |

## Som
O repertório da versão anterior ganhou sino aos 3 s, distorção de cerca de 1 s na virada, dash, golpe, desvio, anel, início de prova, conquista, revelação, sete sons de criatura e asas. Tudo sai dos sons que já vêm no Roblox, recortados e afinados por código. **Ninguém ouviu ainda.** Nenhum áudio foi gerado, comprado ou enviado. A fila de gravação está em [`MANIFEST.json`](../../assets/audio/MANIFEST.json), tudo `PENDING`.

## Defeitos achados e corrigidos
| ID | O que era |
|---|---|
| GT-RESET-F1 | o gancho não aceitava beiradas baixas |
| GT-RESET-F2 | num ângulo raso, o cabo parava e segurava a pessoa no ar |
| GT-RESET-F3 | a Rotunda bloqueava parte de uma rampa |
| GT-RESET-F4 | o púlpito das provas e alguns postes ficavam no meio do caminho |
| GT-RESET-F5 | uma informação do jogo passava do limite de tamanho do Roblox e se perdia |
| GT-RESET-F6 | de longe, o farol perdia as faixas e outros monumentos ficavam incompletos |
| GT-RESET-F7 | não havia nenhum bicho na cidade |

**Observação em aberto (P3):** perto de uma parede do cubo, ou debaixo da pérgola do terraço quando o guardião vira a gravidade, a câmera pode encostar no corpo ou entrar no teto por uma fração de segundo.

## O que não foi testado
- Ninguém jogou ainda. Diversão, clareza do começo e dificuldade: NOT RUN. A meta de 5 a 12 minutos para o básico também.
- Celular de verdade, controle de verdade, outro computador, internet de verdade.
- Party com 3 ou 4 jogadores conectados.
- Salvamento real do Roblox. Só a memória do Studio.
- A sensação do Orbit Stabilizer e o som, por ouvido humano.
- Desempenho com a placa livre e o corpo em movimento.

**Contas antigas de Downtown:** esta ilha não tem Downtown. A conta não é alterada, mas o lugar dela não existe neste arquivo. Para ver Downtown, use a T2.A-X.1.

## Voltar atrás
A T2.A-X.1 está intacta em `build/GravityTown-GTB02-T2AX1-preview.zip`. Os planos da cidade antiga ficaram em `src/gt002/art/legacy`. `main` não foi tocada.

## Riscos abertos
| Risco | Nível |
|---|---|
| Chamadas de desenho 37 a 75 % maiores: celular fraco | P1 antes de publicar |
| Entregas curtas pagam demais | P2 |
| Engasgo de 2 s enquanto a praça carrega | P2 |
| Números do índice e do guardião são um primeiro chute | P2 |
| A arte ainda não foi julgada | dos criadores |
