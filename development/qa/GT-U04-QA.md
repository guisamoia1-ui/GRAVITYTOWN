# GT-U04 — QA de Cloud Harbor (build I, candidata local)

**Data:** 2026-12-27 · **Código testado:** `583d581` · **Ambiente:** Windows 11, Roblox Studio 0.751, RTX 3060, 16 GB
**Estado:** IN_REVIEW, candidata local. **Não publicada.** Com ela, o porto existe inteiro, ligado à Roofline pelo alto e a Millrace por baixo.

| Build | SHA-256 |
|---|---|
| **I** `build/GravityTown-GTU04-preview.rbxlx` | `cb78cbab89706d2a46e2c8afe14d3b30d99eaeb86fc15953e3b9c4abfc058d4a` |
| as anteriores e `GravityLab` (intocadas) | [manifesto](../../build/BUILD_MANIFEST.md) |

**NOT RUN, e sem aprovação:** celular físico · Data Store real · gamepad · experiência publicada · jogador novo sem instrução.

## 1. O que dá para fazer agora
| Bairro | Entradas | Trabalho | Missão | Atalho da gravidade |
|---|---|---|---|---|
| Long Pier | da Roofline, pela Harbor Line; de Riggers' Rest; de Bonded Stores | Ballast Book, Cast-off Orders, Manifest, Hot Supper | The Late Meridian | Harbor Line |
| Riggers' Rest | de Long Pier, pela Rigger Stair | New Rope, Top Line, Storm Card | A Short Line | Crow's Lift |
| Bonded Stores | de Long Pier, pela Bonded Stair; de Millrace, pelo Grain Hoist | Flour for the Fleet, Sealed Crate, Tea Chest | Unclaimed | Grain Hoist |

- **Duas rotas para o porto:** Harbor Line, da Roofline, e Grain Hoist, de Millrace. Com elas, Millrace deixa de ser ponta.
- **O dirigível no cais é cenário atracado.** Não há veículo dirigível, carga física pesada nem cooperação obrigatória nesta fase, como o prompt pede.
- **Riggers' Rest ainda é ponta:** a subida para a capital abre na build J.

## 2. Testes automáticos
| Verificação | Resultado |
|---|---|
| Unitários | 165 de 165 |
| `WARD LONG_PIER` · `WARD RIGGERS_REST` · `WARD BONDED_STORES` | 49 de 49 · 41 de 41 · 41 de 41 |
| `TOUR`, todos os bairros abertos a pé | 38 de 38: treze bairros visitados em 469 s, sem recuperação |
| `GT005` · `GT004U` · `GTU01` | 35 de 35 · 37 de 37 em seis de seis rodadas · 26 de 26 |
| `GT002LOOP` · `GT002ART` · `GT001` · `TAPS` | 52 de 52 · 29 de 29 · 46 de 46 · 8 de 8 |

A suíte `WARD` usa dois clientes e um terceiro que entra tarde. Ela cobre recusa sem licença ou de longe, pagamento único com pedidos repetidos, mensagens malformadas, missões passo a passo, caminhada de ponta a ponta sem recuperação, pontos de borda com a gravidade virando no meio e retorno ao checkpoint do bairro a partir do ponto mais distante. A suíte `TOUR` leva um entregador a pé a cada bairro aberto e de volta ao começo.

## 3. Entregas medidas, a pé e seguindo o guia
| Contrato | Tempo | Paga |
|---|---:|---:|
| Ballast Book, da Roofline a Long Pier | 42 s | 190 Cr |
| Cast-off Orders | 10 s | 80 Cr |
| Manifest, de Long Pier a Bonded Stores | 9 s | 90 Cr |
| Hot Supper, de Long Pier ao topo dos mastros | 24 s | 140 Cr |
| New Rope, da Roofline a Riggers' Rest | 60 s | 240 Cr |
| Top Line | 12 s | 80 Cr |
| Storm Card, do topo dos mastros à Roofline | 43 s | 230 Cr |
| Flour for the Fleet, de Millrace a Bonded Stores | 46 s | 230 Cr |
| Sealed Crate | 8 s | 80 Cr |
| Tea Chest, de Bonded Stores ao mercado | 62 s | 290 Cr |

Nenhuma precisou de recuperação. O marcador nunca se afastou mais de 1 stud do caminho mais curto.

## 4. Custo de desenho
1.888 vistas ao nível dos olhos em treze bairros, qualidade HIGH, limite de 300 desenhos e 400 mil triângulos.

| Bairro | Vistas | Média de desenhos | Pior vista |
|---|---:|---:|---|
| Long Pier | 168 | 83 | 243 desenhos · 298,9 mil triângulos |
| Riggers' Rest | 120 | 70 | 250 desenhos · 264,1 mil triângulos |
| Bonded Stores | 112 | 87 | 216 desenhos · 230,5 mil triângulos |

Nenhuma vista dos três bairros novos passou do limite. Cinco vistas da cidade passaram, todas voltadas para o quarteirão fundador (GT-U02A-C1); a mais cara em desenhos tem 314, e a mais cara em triângulos, 446,7 mil.

**Câmera, por quadro no PC de teste:** 241 µs antes, 16 µs agora. Ela testava os 850 volumes da cidade um a um; agora testa só os que estão em volta do avatar (37 no cais, no máximo 89 ao redor de qualquer balcão), mesmo com pisos e escadas incluídos. O custo deixa de crescer com a cidade.

## 5. Defeitos encontrados e corrigidos
| Defeito | Correção |
|---|---|
| **Dois jogadores no mesmo balcão se empurravam**, e quem chegava por cima caía (GT-004U-Q1; existe nas builds C a H) | Entregadores não colidem entre si. A suíte nova `CROWD` dá 6 de 9 sem a correção e 9 de 9 com ela |
| O avatar cobria a câmera nos patamares das torres (GT-U03-Q1) | Quando uma parede prende a câmera a menos de 6 studs, ele some aos poucos; medido: invisível a 2 studs, inteiro de novo ao sair |
| A entrega no balcão do Pip mostrava a chave do texto, e a estação da Roofline não tinha fala para o Storm Card | Textos escritos. O teste unitário que os acusou já existia |
| **Câmera embaixo da escada** ao descer: por cerca de 3 s só se via a madeira. Existe nas builds E a H | Pisos e escadas dos bairros agora seguram a câmera, como as paredes. Um teste novo olha de cada escada da cidade |
| Dois anéis de Long Pier ficavam na linha da rua | Anéis recuados |
| Sella, da Roofline, ficava atrás da banca, e o guia levava o jogador contra ela | Ela atende ao lado da banca |
| A suíte `WARD` acusou duas vezes um segundo pedido aceito na mesma fase | Não é pagamento dobrado: o relógio do cliente anda 0,07 s à frente do servidor, e a entrega caiu nesse intervalo. O servidor creditou na fase antiga e aceitou o próximo pedido na nova. Provocado de propósito, repetiu-se quatro vezes em quatro, sempre com um só pagamento por fase. A suíte agora pergunta a fase ao servidor: oito rodadas sem falha |
| Uma rodada de `GT001` deu 45 de 46 (`G04`): depois da prova de apertos repetidos, o toque para soltar o anel caiu nos 0,35 s de espera, e o jogador nem chegou a voar | O teste agora solta fora da espera; três rodadas, 46 de 46 |
| `WARD MILLRACE` deu 42 de 43: um jogador empurrado para dentro do Grain Hoist ainda subia quando o prazo de 6 s acabou | O jogador estava a salvo. O prazo passou a cobrir o poço mais alto da cidade, de cerca de 230 studs |

## 6. Riscos abertos
| ID | Prioridade | Risco |
|---|---|---|
| GT-001-T1 · GT-005-T1 · GT-004U-T1 | P1 | Celular físico, Data Store real e jogador novo sem instrução: NOT RUN |
| GT-U02A-C1 | P2 | Vistas do quarteirão fundador acima do limite de triângulos |
| GT-U02A-C2 | P2 | Tempo de montagem da cidade em celular: desconhecido |
| GT-U02B-Q1 | P3 | Falha rara no teste do convidado, sem causa provada |

## 7. Vídeo
[Registro](../PROGRESS_VIDEO_LOG.md): tomada única, sem cortes, conduzida por roteiro. Não é um playtest manual.

| | |
|---|---|
| ![Harbor Line](gtu04/harbor-line.jpg) | ![Long Pier](gtu04/long-pier.jpg) |
| ![Topmast](gtu04/topmast.jpg) | ![Rigger Stair, com a câmera corrigida](gtu04/rigger-stair.jpg) |
| ![Bonded Stores](gtu04/bonded-stores.jpg) | ![Grain Hoist](gtu04/grain-hoist.jpg) |
