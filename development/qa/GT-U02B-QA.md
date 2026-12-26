# GT-U02.B — QA de Tanner's Steps, Chimney Row e Kite Green (build F, candidata local)

**Data:** 2026-12-26 · **Código testado:** `5ac392d` · **Ambiente:** Windows 11, Roblox Studio 0.751, RTX 3060, 16 GB
**Estado:** IN_REVIEW, candidata local. **Não publicada.** Com ela, os três bairros do Upper District e o segundo de Old Uptown existem e pagam trabalho.

| Build | SHA-256 |
|---|---|
| **F** `build/GravityTown-GTU02B-preview.rbxlx` | `f00fcd6c21ee7b9709ab6264b778e7f2ff35a4bd0a65b72853b3c7bd367fb1be` |
| A, B, C, D, E e `GravityLab` (intocadas) | [manifesto](../../build/BUILD_MANIFEST.md) |

**NOT RUN, e sem aprovação:** celular físico · Data Store real · gamepad · experiência publicada · jogador novo sem instrução.

## 1. O que dá para fazer agora
| Bairro | Entradas | Trabalho | Atalho da gravidade |
|---|---|---|---|
| Tanner's Steps | de Clockgate e de Chimney Row | Number Seven, First Hides, Resoled | Hoistway |
| Chimney Row | de Tanner's e da Roofline | Flour, Morning Rolls, Hoops | The Flue |
| Kite Green | da Roofline | Silk Line, Kite Paper, Wind Report | Updraft |

O Upper District agora tem **duas rotas** a partir do quarteirão: por Roofline ou por Tanner's Steps e Chimney Row. Clockgate, Tanner's, Chimney Row e Roofline formam um circuito. Kite Green ainda é ponta: a segunda ligação dele depende de bairros que não existem nesta build.

Nenhum sistema foi escrito para um bairro. Os três são planta em JSON mais módulo de conteúdo; as correções abaixo são comuns a todos.

## 2. Testes automáticos
| Verificação | Resultado |
|---|---|
| Unitários | 156/156 |
| `WARD TANNERS_STEPS` · `CHIMNEY_ROW` · `KITE_GREEN` · `ROOFLINE` | 31/31 · 30/30 · 30/30 · 30/30 |
| `GT005` · `GT004U` · `GTU01` | 35/35 · 37/37 · 26/26 |
| `GT002LOOP` · `GT002ART` · `GT001` · `TAPS` | 52/52 · 29/29 · 46/46 · 8/8 |

**Em qual código.** No código final rodaram unitários, `KITE_GREEN`, `TANNERS_STEPS` (com os testes de borda em outro instante da virada, 30/30), `GT005`, `GT004U`, `GTU01`, `GT002LOOP` e `GT002ART`. `CHIMNEY_ROW`, `ROOFLINE`, `GT001` e `TAPS` rodaram no commit `89120a0`, antes da mudança que só decide o que o cliente desenha de longe.

As suítes `WARD` usam dois clientes e um terceiro que entra tarde: recusa sem licença ou de longe, pagamento único com pedidos repetidos, mensagens malformadas, caminhada de ponta a ponta sem recuperação, 26 pontos de borda com a gravidade virando no meio, e retorno ao ponto de controle do bairro.

**Uma falha intermitente, sem causa provada.** Na primeira rodada, `GT005` deu 34/35: o convidado do teste P02 terminou com 0 Credits. Repeti a suíte sete vezes e deu 35/35 em todas. O teste passou a dizer onde o entregador estava e o que carregava, para a próxima vez. Registrado como GT-U02B-Q1.

## 3. Entregas medidas, a pé e seguindo o guia
| Contrato | Tempo | Paga |
|---|---:|---:|
| Number Seven | 15 s | 90 Cr, 1 Rep |
| First Hides | 13 s | 90 Cr, 1 Rep |
| Resoled | 24 s | 110 Cr, 1 Rep |
| Flour | 35 s | 190 Cr, 2 Rep |
| Morning Rolls | 22 s | 100 Cr, 1 Rep |
| Hoops | 31 s | 160 Cr, 2 Rep |
| Silk Line | 21 s | 130 Cr, 2 Rep |
| Kite Paper | 7 s | 70 Cr, 1 Rep |
| Wind Report | 19 s | 110 Cr, 1 Rep |

## 4. Custo de desenho
Medido com `UptownViewCost`, na qualidade alta: 87 pontos de rua, oito direções em cada um, 696 vistas. Limite: 300 desenhos e 400 mil triângulos.

| Versão | Vistas acima do limite | Pior vista |
|---|---:|---|
| Antes das correções | 54 | 441 desenhos, 575 mil triângulos |
| **Build F** | **4** | 302 desenhos, 433,9 mil triângulos |

| Bairro | Mais desenhos numa vista |
|---|---:|
| Clockgate | 302 |
| Roofline | 285 |
| Chimney Row | 253 |
| Tanner's Steps | 238 |
| Kite Green | 169 |

As quatro vistas que sobram olham o quarteirão fundador inteiro, da ponta oeste. O excesso é a malha antiga do quarteirão, não os bairros novos (GT-U02A-C1). A medida é do Studio neste PC; em celular, NOT RUN.

## 5. Defeitos encontrados e corrigidos
| Defeito | Correção |
|---|---|
| O guia mandava atravessar casas para chegar ao pé da coluna de Tanner's, e nas escadas se perdia por medir em três dimensões | As ruas vão até a soleira de cada coluna; a posição na rua é medida na planta. Um teste percorre cada entrega de porta a porta, nas duas fases |
| Um anel e um poste ficavam no meio do caminho | Fora da rua |
| O quarteirão fundador era desenhado inteiro mesmo visto de outro bairro: 239 dos 437 desenhos na pior vista | De outro bairro, a mais de 100 studs, ficam paredes, telhados, janelas acesas e marcos; ferragens, plantas e miudezas somem |

## 6. Riscos abertos
| ID | Prioridade | Risco |
|---|---|---|
| GT-001-T1 · GT-005-T1 · GT-004U-T1 | P1 | Celular físico, Data Store real e jogador novo sem instrução: NOT RUN |
| GT-U02B-Q1 | P3 | Uma falha em oito rodadas no teste do convidado, sem causa provada |
| GT-U02A-C1 | P2 | Quatro vistas do quarteirão fundador acima do limite, até 8,5% em triângulos |
| GT-U02A-C2 | P2 | Tempo de montagem da cidade em celular: desconhecido |
| GT-005-Q1 | P3 | Saída lenta com rede ruim |

## 7. Imagens
[Tanner's Steps](gtu02b/tanners-steps.jpg) · [Chimney Row](gtu02b/chimney-row.jpg) · [Kite Green](gtu02b/kite-green.jpg)

## 8. Vídeo
[Registro](../PROGRESS_VIDEO_LOG.md): tomada única, sem cortes, conduzida por roteiro. Não é um playtest manual.
