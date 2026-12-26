# GT-U01 — QA do quarteirão fundador de Old UPtown (candidato)

**Data:** 2026-12-26 · **Commit testado:** `89699bc` · **Ambiente:** Windows 11, Roblox Studio 0.751, RTX 3060, 16 GB

| Build | SHA-256 |
|---|---|
| `build/GravityTown-GTU01-preview.rbxlx` (checkpoint B) | `621f3602a0595168d734b0a6a6f340ce8de5fc469ee32ca84c45e3a607cd83a8` |
| `build/GravityTown-GT002.rbxlx` (checkpoint A, intocada) | `9cd8954ab87056f075a967c1e6154d263c074824e83ec3065cc556aa4a37bb26` |
| `build/GravityLab.rbxlx` (GT-001, intocada) | `742e16f21eda6091bf090949b2e67fc8693d95693d1ce338aa07de79ebf29054` |

**Resumo:** o quarteirão é jogável do começo ao fim no Studio, com dois jogadores e entrada tardia, e todas as suítes anteriores continuam passando. Nenhum P0 ou P1 aberto no jogo. **Celular físico, gamepad e experiência publicada não foram testados.** O candidato não está aprovado: falta a revisão dos criadores.

## 1. Testes automáticos na build entregue
| Verificação | Resultado |
|---|---|
| Unitários GT-001 | 33/33 |
| Unitários GT-002 | 22/22 |
| Unitários GT-U01 (novos) | 16/16 |
| Suíte `GTU01` (nova, 2 clientes + 1 tardio) | 26/26 |
| Suíte `GT002LOOP` | 52/52 |
| Suíte `GT002ART` | 29/29 |
| Suíte `GT001` | 46/46 |
| Clone limpo, reconstruído | Hash idêntico |

O arquivo testado e o entregue têm o mesmo SHA-256. As suítes aceleram o ciclo de gravidade; o ciclo real de 60 s + 60 s foi jogado no vídeo.

**Dois testes antigos foram ajustados, nenhum foi apagado:**
- `GT002LOOP` compra o Mk II na linha 4 do quadro. Era a linha 3; a Dispatch ganhou um contrato.
- `GT002ART` espera três placas de gravidade. Eram duas; a torre tem a sua.

## 2. Gate B
| Exigência | Resultado | Evidência |
|---|---|---|
| Local, Upper e Return | PASS | `GT002LOOP` e vídeo |
| Dois contratos novos | PASS | `GTU01`: aceitos no balcão certo, pagos uma vez, recusados fora do lugar |
| Recuperação | PASS | `R` volta ao último checkpoint, agora também na torre |
| Entrada tardia | PASS | O terceiro cliente recebe o bairro montado, as pessoas e os relógios certos |
| Transações com dois clientes | PASS | Cinco pedidos simultâneos pagam uma vez; contrato de outro jogador é recusado |
| Colisões | PASS | Rua aberta e caminho coberto ligam todos os balcões; nada novo no vão de voo |
| Quem é erguido volta | PASS | A rede sobre a praça segura o jogador, que cai de volta sem recuperação |
| Câmera | PASS no desktop | Defeito do mirante corrigido (seção 4) |
| Tempo até a primeira entrega | 8,5 s na rota do vídeo; 2,4 s na suíte | Conduzido por script: é o melhor caso, não o de um jogador novo |
| FPS e memória | PASS no desktop · **NOT RUN no celular** | Seção 3 |
| Comparação com A | Feita | [Mesmas câmeras, antes e depois](gtu01/gt002b-vs-gtu01.jpg) |

## 3. Medidas
**Caminhos.** Dispatch → torre pela rua: 4,8 s. Mercado → Mara só por baixo dos telhados, com a gravidade em UP: 11,8 s, sem sair do chão. Da Dispatch ao mercado, o caminho todo coberto tem cerca de 184 studs; pela rua são 85.

**Ganho.** Na rota do vídeo, o Mk II foi comprado **51 s** depois do primeiro movimento. No GT-002.B eram 125 s. Os dois contratos novos deixam a melhoria ainda mais barata. Não mexi nos preços.

**Desempenho** (Studio, viewport 1480×832, limite de 60 FPS):
| Vista | Quadro médio | p95 | Triângulos | Draw calls |
|---|---|---|---|---|
| Spawn, para a rua | 16,67 ms | 17,7 ms | 347 mil | 434 |
| Rua, para a praça | 16,67 ms | 17,7 ms | 248 mil | 316 |
| Praça, para a rua | 16,67 ms | 17,6 ms | 365 mil | 411 |
| Mercado | 16,67 ms | 17,5 ms | 149 mil | 115 |
| Tinker Row | 16,67 ms | 17,7 ms | 246 mil | 297 |
| Pátio de carga | 16,67 ms | 17,6 ms | 256 mil | 335 |
| Roof 7 | 16,67 ms | 17,7 ms | 219 mil | 261 |
| Mirante, para baixo | 16,67 ms | 17,8 ms | 324 mil | 325 |
| Vista aérea | 16,67 ms | 17,7 ms | 385 mil | 450 |

A placa de vídeo usa de 4,9 a 5,9 ms dos 16,7 ms de cada quadro. Comparado com A, são cerca de **duas vezes mais triângulos e draw calls**. As texturas passaram de 61 para 98 MB; as malhas continuam em 8 MB. A cidade inteira é montada em 6,6 s, contra 6,4 s em A, porque agora começa pelo que está perto do jogador. **O celular é o maior risco técnico deste candidato.**

## 4. Defeitos encontrados e corrigidos
| Defeito | Correção |
|---|---|
| No mirante, a câmera colava no chapéu do avatar ou na pedra | Pilares finos, sino menor e mais alto, e um limite de câmera no telhado |
| O quadro com quatro linhas não caberia em telas baixas | Ele se ajusta ao espaço entre o relógio e a borda. Em 360 px de altura, botões de 44 px |
| O jogador ficava preso na esquina do mercado | Havia dois pilares no mesmo lugar |
| Uma fresta a céu aberto entre a praça e a rua de cima não tinha rede | Rede completada; um teste cobre toda área aberta |
| O balcão da torre ficava fora de alcance para quem vinha da rua | Balcão reposicionado |
| Um morador estava a céu aberto, onde a gravidade o ergueria | Movido para baixo do telhado; há teste para isso |
| O vidro da galeria sumia visto de baixo | O vidro agora tem as duas faces |

## 5. Limites conhecidos
| ID | Sev. | Limite |
|---|---|---|
| GT-U01-T1 | P1 | Celular físico: **NOT RUN**. Mesma pendência do GT-001-T1, agora com o dobro de geometria |
| GT-U01-T2 | P1 | Experiência publicada e internet real: NOT RUN. Exige autorização |
| GT-U01-B1 | P2 | Mk II comprado em 51 s no melhor caso. Decisão de economia, não defeito de código |
| GT-U01-V1 | P3 | Os painéis de vidro na entrada norte da galeria duplicam a imagem quando vistos quase de lado |
| GT-U01-V2 | P3 | Do ponto exato do spawn só se vê a base da torre. O mostrador aparece depois de 12 a 24 studs de rua |
| GT-U01-V3 | P3 | O relógio do HUD cobre parte dos letreiros altos, como LAUNCH e UPTOWN MARKET |
| GT-U01-V4 | P3 | Os caixotes do laboratório no pátio continuam simples: são objetos de teste da gravidade |

Seguem abertos do marco anterior: GT-001-B1, GT-001-T2, GT-002-UX1 e GT-002-V2. O sino ainda não tem som, e os moradores não têm diálogo.

## 6. Referências abertas e o que virou jogo
| Imagem | O que vi | No jogo |
|---|---|---|
| REF-U01 | Toldos verde e creme, arcos de tijolo com pedra, estação de ferro e vidro, trilhos de latão no piso, redes douradas, capital branca com relógio | Torre, mercado de ferro e vidro, galeria, trilhos no piso, rede sobre a praça, capital no horizonte |
| REF-001 A, B, D | Ruas em camadas, lojas estreitas com janelas acesas, corrimãos de cobre | Praça e Tinker Row, com lojas dos dois lados |
| REF-008 | Âncoras, redes e zonas protegidas como parte da arquitetura | Quatro anéis na praça; todo telhado é zona segura e tem placa |
| VHS-01B, 01C, 02A, 02C, 04A, 04B | Feira, corgi de colete, painel de abas, quiosque, praça com bancos | Pip, Mara, Nico, o guardião da torre, o corgi, o painel da torre e os bancos |

As pranchas são conceitos. A arquitetura é geometria original gerada por código; personagens, sino e painel vêm da biblioteca UPtown.

## 7. Evidências
[Praça](gtu01/uptown-square.jpg) · [vista de cima](gtu01/uptown-from-above.jpg) · [mercado](gtu01/uptown-market.jpg) · [rua](gtu01/uptown-street.jpg) · [Roof 7](gtu01/uptown-roof7.jpg) · [mirante](gtu01/uptown-lookout.jpg) · [quarteirão inteiro](gtu01/uptown-block.jpg)

Com o HUD: [pegando a carga no mercado](gtu01/play-market.jpg) · [caminho coberto em UP](gtu01/play-covered.jpg) · [preso na rede](gtu01/play-net.jpg)

O [vídeo](../PROGRESS_VIDEO_LOG.md) foi conduzido por script com as mesmas ações de um jogador. Prova que funciona, não que é claro ou divertido.

Como repetir: [runbook](../GT-U01-RUNBOOK.md#testes).
