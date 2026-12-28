# GT-U07 — QA da build L (candidata única ao U-GATE)

**Estado:** implementada e testada no Studio. Nada desta etapa foi publicado. **O U-GATE não está aprovado:** só os criadores podem aprová-lo, por escrito, depois do [playtest único](../GT-U07-GATE-PLAYTEST.md).
**Arquivo final:** `build/GravityTown-GTU07-preview.rbxlx`, SHA-256 `67f197a5870bc20d013c4f479fa52c8a0cc213280b254a33a18dbecb83146846`, código do commit `07199fb`.
**Especificação:** [prompt L](../../prompts/GT-U07-BUILD-L-UPTOWN-GATE.md) · [revisão da K](../GT-U06-K-DIRECTION-REVIEW.md) · [plano das fases 3 a 5](../PHASES-3-5-PRODUCTION_PLAN.md)
**Ambiente:** 28/12/2026, Windows 11, Roblox Studio 0.751, RTX 3060, 16 GB. Os vários clientes de cada sessão rodam neste mesmo computador.

Nenhum bairro, contrato, equipamento, preço, licença ou número de física mudou. A L deixa a K mais segura, mais estável e mais rápida para salvar.

## L0. Linha de base: a build K, antes de qualquer mudança
| Verificação | Resultado |
|---|---|
| Hash do arquivo congelado | `0b3f1762…`, igual ao manifesto |
| Refeita do zero a partir de `db39ad6` | idêntica, byte a byte |
| Unitários | 209 de 209 |
| `GT001`, a física original | 46 de 46 |
| Os primeiros 30 s de um jogador (`ENTRY`, suíte nova, um cliente) | 5 de 5; praça desenhada em 7,4 a 8,5 s |
| Toques mais curtos que um quadro, com teclas reais | **7 de 10 vistos pelo motor.** Os outros três sumiam sem aviso (GT-U07-E2) |

## O que mudou, e por quê
| Área | Build K | Build L |
|---|---|---|
| **Dinheiro ganho** | gravado em até 6 s ou mais | gravado cerca de **1 s** depois. O pior caso medido foi 1,12 s, com um armazém de teste que leva 0,1 s |
| **Licença reconhecida ao entrar** | esperava a próxima mudança da conta | gravada na hora |
| **Toque curto** | podia sumir | o jogo ouve a própria tecla. 8 de 8 toques curtos chegaram ao servidor; o motor, sozinho, viu 3 |
| **Montagem da cidade** | uma malha prendia o quadro por até 33 ms, com o jogador já andando | a maior porção leva menos de **2 ms** |
| **Rede ruim: resposta do jogo** | até **15,9 s**, atrás da arte dos bairros | até **0,83 s** |
| **Rede ruim: apertar chegando ao balcão** | o servidor recusava | espera até 0,6 s pelo personagem e atende |
| **Quem recebe a arte** | qualquer nome da lista, a pedido do cliente | só quem está a menos de 560 studs do bairro, **pela posição que o servidor conhece**. Cota de 40 MB por conta, que sair e voltar não renova, e ritmo máximo por jogador e por servidor |
| **Guia com a gravidade para cima** | fazia esperar em lugar aberto na Windlass Gallery e no Roof 7 | espera sempre sob cobertura (GT-U07-R1) |

Decisões D-087 a D-090, D-093 e D-094 no [DECISION_LOG](../../DECISION_LOG.md).

## L1. Entrada, toques e caminhos
### Os primeiros 30 segundos (`ENTRY`)
Contas vazias, sem preparo. O roteiro empurra o direcional desde o primeiro instante, aceita e leva a primeira encomenda. Tudo é contado a partir do momento em que o cliente começa a rodar.

| Medida | Um cliente | Três clientes juntos |
|---|---:|---:|
| Avatar obedece | 3,6 s | 5,1 a 6,7 s |
| Caixa nas costas | 4,4 s | 5,9 a 7,5 s |
| Praça desenhada | 8,3 s | 11,7 a 12,8 s |
| Resposta do servidor, valor do meio e pior | 32 e 43 ms | 32 a 48 ms, pior 111 ms |
| Memória do cliente, pico | 2,67 GB | 2,22 a 2,97 GB |
| Arte recebida em 30 s | 20,3 MB | 20,3 MB cada |
| Maior parada do servidor | 1,05 s | 1,37 s |

- **O jogo não espera a arte.** Aceitar, segurar, ser guiado e receber funcionam com a cidade ainda em silhueta.
- **As paradas de perto de 1 s são da abertura do servidor**, antes de alguém entrar. Uma sonda mostrou que cada entrada custa até 0,45 s (GT-U07-E4).
- **Três clientes é o máximo que este computador aguenta.** Oito jogadores: **NOT RUN** (GT-U07-T1).
- **Rodadas ruins com três clientes, durante o desenvolvimento.** Em uma, os três ficaram com um quadro de 8,5 s na largada, com o computador sobrecarregado: 6 de 13, com quatro toques perdidos. Um toque que o servidor não vê em 0,6 s é descartado de propósito, para não valer tarde demais. Em outra, um cliente não levou a encomenda, e a suíte ainda não registrava o motivo. **A causa dessa não foi provada.** As últimas rodadas foram todas 13 de 13.
- O pico de memória inclui o próprio Studio. Não é a memória de um celular.


### Os 22 portões, com a carga nas costas (`LINKS`, suíte nova)
Cada ligação entre bairros foi atravessada nos dois sentidos, com carga normal, frágil, pesada e expressa, enquanto a gravidade vira a cada 25 s. Isso inclui as duas rotas do Grain Hoist.

- **Primeira rodada: 86 de 90.** Na Windlass Gallery, quem esperava a virada na ponte entre o quarteirão fundador e a Roofline caía para cima e perdia a encomenda: o ponto de espera ficava 2,8 studs fora do toldo. O defeito existia desde a build E.
- **Depois do conserto: 92 de 92**, sem nenhuma queda.
- Um teste novo confere todos os pontos de espera da cidade contra as zonas seguras de verdade. As únicas exceções são as bocas dos poços, onde a própria virada é o caminho.

### Flour for the Fleet, no relógio do jogo (`ROUTES` com o ciclo real)
Na K, duas linhas ficaram sem número, porque a gravidade parada para sempre fazia o guia esperar. Com o ciclo de 60 s + 60 s:

| Encomenda pega no começo de | Seguindo o guia | Só por caminho coberto |
|---|---:|---:|
| UP | **37,4 s**, pelo Grain Hoist, sem virada | 88,8 s, uma virada |
| DOWN | 83,6 s: anda até o poço e espera a virada | 88,8 s, uma virada |

16 de 16, condição 100 em todas, com dois clientes. Com todos os equipamentos os tempos caem no máximo 1 s. O guia escolhe certo nos dois casos, e **ninguém fica preso esperando**: era um limite do teste antigo, não do jogo.

### Sem arte e em qualidade baixa
| Condição | Suíte | Resultado |
|---|---|---|
| **Sem arte nenhuma** (o que se vê se o dono não ligar Mesh / Image APIs) | `GT002LOOP` · `ENTRY` | 52 de 52 · 5 de 5 |
| | `GTU06` | 105 de 106. A que falta pede o retrato do **modelo desenhado** da peça, que esse modo não tem; o painel mostra a versão simples |
| **Qualidade baixa** | `GT002LOOP` · `ENTRY` | 52 de 52 · 5 de 5 |

Aceitar, levar, segurar, comprar, vestir, ser guiado e receber não dependem da arte.

### Rede ruim simulada (GT-U07-N1 a N4)
O Studio atrasa cada pacote 110 ms na ida e 110 ms na volta, com oscilação de 40 ms e 0,5% de perda em cada sentido. É o máximo de perda que a ferramenta permite. Uma ida e volta do jogo, sem espera, passa de 32 para 316 ms.

**O que apareceu:** a build K tinha um defeito que a rede boa escondia. A arte dos bairros enchia a fila da conexão, e tudo o que o jogador fazia esperava atrás dela.

| Versão | Pior resposta do jogo depois da entrada, na rede ruim |
|---|---:|
| Build K | 15,9 s |
| Primeira versão da L (`3e61673`) | 3,7 s |
| **Build L entregue** | **0,70 a 0,83 s** |
| Mesma medida, sem arte nenhuma | 0,77 s |

Na rede boa nada mudou: 32 ms no meio e a mesma arte no mesmo tempo. **O preço:** na rede ruim, os bairros vizinhos levam uns 55 s para aparecer inteiros, e não 30 s, do mais perto ao mais longe.

Com as respostas em dia, as suítes mostraram mais três defeitos, também corrigidos: N2, N3 e N4, na tabela do fim.

| Suíte na rede ruim | Primeira versão da L | Build L entregue |
|---|---:|---:|
| `GT002LOOP` | 33 de 52 | **52 de 52** |
| `GTU06` | 92 de 108 | **106 de 106** |
| `GT005` | 32 de 35 | **35 de 35** |
| `GT004U` | não rodou | **37 de 37** |
| `ENTRY`, um cliente | 4 de 5 | **5 de 5** |
| `EARLY`, suíte nova | — | **5 de 5** (sem a correção N2: 1 de 5) |
| `WARD MILLRACE` | não rodou | **43 de 43** |
| `GT001` | 42 de 45 | 41 de 45 |

- **As quatro que faltam no `GT001`** nascem de um cliente que sai segurando uma argola. No simulador, o aviso de saída morre junto com o processo do cliente, e o servidor ainda não o tinha percebido depois de 60 s. Duas conferem essa saída. As outras duas comparam a lista de viradas, que o servidor continua contando enquanto espera. Com a espera curta de antes eram duas falhas, e não quatro. A saída com rede ruim passou na `GT002LOOP` e na `GT005`, inclusive a trava do perfil.
- **Os roteiros também mudaram.** Quando o atraso passa de 80 ms, e só então, eles dão mais tempo para a resposta chegar: 1,2 s a mais por resposta e até 45 s a mais numa saída ou num percurso. O limite da `ENTRY` passa de 0,5 para 1,2 s. **Na rede normal, todos os limites continuam os mesmos.**
- Em nenhuma rodada, com qualquer versão, houve pagamento, compra ou licença errados.
- **Isto não é a internet.** Celular em rede móvel continua NOT RUN.

## L2. Dados, segurança e escala
- **Esquema 2 do perfil: sem mudança.** Perfis das builds D a K abrem iguais.
- **Janela de perda (D-087).** O que foi pago, comprado ou concedido é gravado cerca de 1 s depois, no máximo cinco gravações rápidas seguidas. Se o servidor cair exatamente nesse segundo, a última entrega pode se perder. **Nunca é zero**, e o jogo só diz "Progress saved" quando o armazém confirma.
- **Limites do Roblox** conferidos na documentação de 18/12/2026: 4 MB por minuto e por chave para gravar. O ritmo novo fica muito abaixo disso.
- **Pedidos de arte inventados, distantes, repetidos ou em excesso** não recebem nada e não derrubam o servidor (unitários `Art_Test`).
- **Outro distrito cabe sem código novo.** Com dados fictícios, que **não** vão no jogo: um bairro de outra região, uma segunda escada de licenças e um perfil da próxima versão. Detalhes no [preflight da fase 3](../../systems/GT-U07-PHASE-3-PREFLIGHT.md).

## L3. Testes automáticos sobre o arquivo final
Todas sobre o arquivo final, com clientes reais na mesma máquina, enquanto o computador também era usado para outras coisas.

| Suíte | Resultado | O que cobre |
|---|---|---|
| Unitários | **227 de 227** | 33 + 23 + 16 + 24 + 41 + 44 + 28 + 18 novos |
| `GT001` | **9 rodadas inteiras em 13**, 46 de 46. Nas outras quatro, 45 de 46: ver a nota | a física, o relógio, a âncora e a recuperação originais |
| `TAPS` · com a cidade sendo montada | **8 de 8** · **5 de 5** | toques muito curtos |
| `GT002LOOP` · `GT002ART` | **52 de 52** · **29 de 29** | entrega, pagamento, compra; arte do quarteirão fundador |
| `GT004U` · `GTU01` · `CROWD` | **37 de 37** · **26 de 26** · **9 de 9** | primeiro turno e toque; torre e telhados; gente na rua |
| `GT005` | **35 de 35** | falhas de gravação, nova tentativa, trava entre servidores, perfil danificado ou futuro |
| `GTU06` | **106 de 106** | licenças, seis compras, encaixes, cargas, prazos, entrada tardia, pedidos inválidos, morte e volta |
| `EARLY` | **5 de 5** | pedidos feitos correndo, antes de o servidor ver o personagem no balcão |
| `ENTRY`, um cliente | **5 de 5** | os primeiros 30 s |
| `ENTRY`, três clientes | **13 de 13** | o mesmo, três juntos |
| `WARD`, 15 bairros | **653 de 653** | cada bairro a pé e pelos atalhos, contratos, moradores, missões |
| `TOUR` | **47 de 47** | a cidade inteira, com a arte chegando por aproximação |
| `LINKS` | **92 de 92** | os 22 portões com quatro cargas |
| `ROUTES`, no ciclo do jogo | **16 de 16** | a farinha do Harbor, acima |
| `ROUTES`, gravidade parada | 22 de 24 medidas | os mesmos tempos da K. As duas sem número são o limite explicado acima |
| `JOURNEY` | **110 de 110** | duas contas vazias, do zero à última licença, com e sem compras |
| Rede ruim simulada | **324 de 328** em oito suítes | a tabela da seção L1 |

- **`GT001`, a nota.** Em três das 13 rodadas, o cliente leu por um quadro uma subida de 27,6 a 28,5 studs/s, e o limite do teste é 27. **No servidor, que é quem decide, o máximo foi 26,0 em todas as rodadas em que li o número.** Os valores andam em degraus de um passo da simulação, e só apareceram com a arte sendo montada: nenhuma vez em quatro rodadas sem arte. Em outra rodada, o teste de apertos repetidos viu 2 mudanças de estado e pede mais de 2; isso também aconteceu uma vez sem arte. Nenhum estado impossível. **Na build K foram 7 rodadas inteiras em 7**, então a diferença fica aberta como GT-U07-C1, P3. O limite do teste não foi mexido.
- **`JOURNEY`:** a primeira licença sai aos 0,9 min e a quarta aos 10 min, com e sem compras. Na rodada cujo diário inteiro foi guardado, feita na versão `3e61673`, a última saiu aos 20,5 min sem compras e aos 23,2 min com elas. O roteiro sabe o caminho: uma pessoa leva mais.
- **O arquivo foi refeito duas vezes hoje.** As versões `3e61673` e `c06acd1` passaram pelas suítes antes, mas não são a entrega. Tudo nesta tabela foi repetido no arquivo final.
- Alguns avisos nas rodadas vêm da lista de jogadores do próprio Roblox (`Invalid value for enum CreatorType`), e não do jogo.

**NOT RUN:** celular físico e 30 FPS · Data Store real · servidor do Roblox e internet entre máquinas · oito jogadores · gamepad · jogador novo.

## Desempenho, K e L no mesmo computador
| Medida | Build K | Build L |
|---|---:|---:|
| Maior porção de montagem, com o jogador já andando | até 33 ms | menos de **2 ms** |
| Dinheiro confirmado no armazém | 6 s ou mais | cerca de **1 s** |
| Pior resposta na rede ruim | 15,9 s | **0,83 s** |
| Praça desenhada, um cliente | **7,4 a 8,5 s** | 8,3 a 9,1 s |
| Memória do cliente, pico nos primeiros 30 s | 2,45 a 2,58 GB | 2,64 a 2,67 GB |
| Memória antes e depois da cidade inteira | não medida | 2.511 → 2.586 MB, numa versão anterior da L |
| Quadros por segundo no filme do primeiro turno, 60 no máximo | — | 59,9 no meio; pior quadro de 132 ms |

- **A praça termina até 1 s mais tarde que na K.** É o preço das porções curtas. O jogador já está andando e entregando nesse tempo.
- A memória inclui o próprio Studio. Tudo foi medido em um PC com RTX 3060. **Nada disto fala de um celular.**

## Defeitos encontrados nesta etapa
| ID | O que era | Situação |
|---|---|---|
| GT-U07-E1 | Montar uma malha grande prendia um quadro inteiro | **Corrigido.** De até 33 ms para menos de 2 ms por porção |
| GT-U07-E2 | Um toque mais curto que um quadro sumia sem aviso | **Corrigido** e provado com teclas reais. O botão na tela usa o mesmo caminho, mas **não** foi provado: a ferramenta não consegue clicar tão rápido |
| GT-U07-R1 | O guia fazia esperar a virada em lugar aberto | **Corrigido.** Existia desde a build E |
| GT-U07-E3 | Um quadro de 2 a 5 s ao entrar e outro perto de 0,2 s aos 14 s | **Do Studio.** Aparecem igual no arquivo do GravityLab, que não tem cidade. Medir de novo no jogo publicado |
| GT-U07-N1 | **P1.** Na rede ruim, o jogo esperava atrás da arte | **Corrigido:** no máximo 300 KB de arte a caminho de cada jogador |
| GT-U07-N2 | **P1.** Na rede ruim, quem chegava correndo ao balcão e apertava era recusado | **Corrigido.** O mesmo código já estava na build A |
| GT-U07-N3 | **P1.** Um modelo que chegava depois de 60 s segurava a arte seguinte por até 90 s | **Corrigido** antes da entrega |
| GT-U07-N4 | **P3.** O quadro de contratos abria e fechava se o botão fosse apertado no instante do pagamento | **Corrigido** |
| GT-U07-N5 | **P2.** Perto de 2 Mbit/s, uma ação ainda pode esperar cerca de 1,2 s | **Aberto.** É conta, não medição. Medir em rede móvel |
| GT-U07-E4 | **P2.** O servidor para por até 0,45 s quando alguém entra | **Aberto.** Medido com três clientes no mesmo PC. As paradas de perto de 1 s são da abertura do servidor, sem ninguém dentro |
| GT-U07-C1 | **P3.** O cliente lê, por um quadro, uma subida até 2,5 studs/s acima do teto enquanto a arte é montada | **Aberto.** O servidor nunca passa do teto. Medir no jogo publicado |
| GT-U07-M1 | Depois da cidade inteira, a memória fica uns 75 MB acima | **Aberto, P2.** 2.511 → 2.586 MB. Medir em celular antes de mexer |
| — | Dois testes passavam do tempo de execução com 41 balcões | Defeito dos testes: refaziam a mesma conta milhares de vezes. Nenhuma verificação foi afrouxada |

Nenhum P0 ou P1 local aberto.

## Riscos que só o playtest responde
- **Celular:** 30 FPS, calor, toque e tempo de entrada em rede móvel.
- **Salvamento real:** tudo aqui usou a memória do Studio. Um armazém de teste que funciona **não** prova o do Roblox.
- **Ritmo:** o roteiro sabe o caminho e não erra. Uma pessoa leva outro tempo.

## Vídeos
| Vídeo | O que é |
|---|---|
| `progress-videos/2026-12-28_GT-U07_3e61673_v01_first-shift-uncut.mp4` | O primeiro turno inteiro, 2 min 19 s, uma tomada sem cortes, conta vazia, **nada preparado** |
| `progress-videos/2026-12-28_GT-U07_3e61673_v01_compare-builds-J-K.mp4` | J, K e L lado a lado na mesma rota, 30 s, sem cortes. Dinheiro, licenças e equipamentos **preparados** |

- Os dois são conduzidos por roteiro, no Studio. **Não são playtest manual.**
- **Foram gravados com a versão `3e61673` da L**, horas antes das quatro correções de rede. O arquivo entregue é o `07199fb`. A diferença não aparece em rede boa, que é a do filme.
- Detalhes, hashes e o que não aparece: [registro de vídeos](../PROGRESS_VIDEO_LOG.md).
