# GT-U02.C — QA de Tramshed e Millrace (build G, candidata local)

**Data:** 2026-12-26 · **Código testado:** `f1520f2` · **Ambiente:** Windows 11, Roblox Studio 0.751, RTX 3060, 16 GB
**Estado:** IN_REVIEW, candidata local. **Não publicada.** Com ela, os quatro bairros de Old Uptown existem e pagam trabalho.

| Build | SHA-256 |
|---|---|
| **G** `build/GravityTown-GTU02C-preview.rbxlx` | `98382bfdc2c9c724d90497b2869c206dc9640c5b56d3fbae0fb1ca9b15c0dcca` |
| as anteriores e `GravityLab` (intocadas) | [manifesto](../../build/BUILD_MANIFEST.md) |

**NOT RUN, e sem aprovação:** celular físico · Data Store real · gamepad · experiência publicada · jogador novo sem instrução.

## 1. O que dá para fazer agora
| Bairro | Entradas | Trabalho | Missão | Atalho da gravidade |
|---|---|---|---|---|
| Tramshed | de Clockgate, pelo Shaft Walk | Morning Sort, Signal Lamps, Parcels for No. 7, A New Axle | The Late Eleven, A Parcel Without an Address | Car Lift |
| Millrace | de Clockgate, pela Mill Stair | Grain, Broken Paddle, Flour Run | The Quiet Wheel | The Sluice |

- **Trabalho por mais de um bairro:** A New Axle vai dos galpões de bondes até Millrace. Flour Run sobe do moinho até a padaria de Chimney Row e passa por quatro bairros.
- **Missões:** o servidor avança e paga; o cliente só mostra. Falar de longe, fora de ordem ou com a pessoa errada não faz nada. Repetir o último passo não paga de novo. Um arquivo salvo antigo, sem missões, continua válido.
- **Tramshed e Millrace ainda são pontas:** cada um tem uma ligação só, com Clockgate. As segundas dependem do porto (build I).

## 2. Testes automáticos
| Verificação | Resultado |
|---|---|
| Unitários | 161 de 161 |
| `WARD TRAMSHED` · `WARD MILLRACE` | 59 de 59 · 42 de 42. Roofline, Chimney Row e Kite Green, 31 de 31 cada, e Tanner's Steps, 32 de 32, foram repetidos no mesmo código |
| `TOUR`, todos os bairros abertos a pé | 20 de 20: sete bairros visitados em 172 s, sem recuperação, com retorno ao checkpoint em cada um |
| `GT005` · `GT004U` · `GTU01` | 35 de 35 · 37 de 37 · 26 de 26 |
| `GT002LOOP` · `GT002ART` · `GT001` · `TAPS` | 52 de 52 · 29 de 29 · 46 de 46 · 8 de 8. Uma rodada de `GT002LOOP` feita com o PC ocupado deu 51 de 52: a vantagem de direção do Mk II mediu 7%, contra 15% esperados. Repetida com o PC livre, mediu 17% e passou |

A suíte `WARD` usa dois clientes e um terceiro que entra tarde. Ela cobre recusa sem licença ou de longe, pagamento único com pedidos repetidos, mensagens malformadas, missões passo a passo, caminhada de ponta a ponta sem recuperação, pontos de borda com a gravidade virando no meio e retorno ao checkpoint do bairro a partir do ponto mais distante. A suíte `TOUR` leva um entregador a pé a cada bairro aberto e de volta ao começo.

## 3. Entregas medidas, a pé e seguindo o guia
| Contrato | Tempo | Paga |
|---|---:|---:|
| Morning Sort, de Clockgate ao Tramshed | 9 s | 80 Cr |
| Signal Lamps | 9 s | 80 Cr |
| Parcels for No. 7, do Tramshed a Tanner's Steps | 21 s | 170 Cr |
| A New Axle, do Tramshed a Millrace | 38 s | 220 Cr |
| Grain, de Clockgate a Millrace | 9 s | 80 Cr |
| Broken Paddle | 10 s | 80 Cr |
| Flour Run, de Millrace a Chimney Row | 39 a 46 s | 260 Cr |

Nenhuma precisou de recuperação. O marcador nunca se afastou mais de 2 studs do caminho mais curto.

## 4. Custo de desenho
Qualidade HIGH, 872 vistas de rua em sete bairros. O limite do padrão é de 300 draw calls e 400 mil triângulos por vista.

| Bairro | Média de draws | Pior vista |
|---|---:|---|
| Tramshed | 112 | 239 draws, 342 mil triângulos |
| Millrace | 118 | 290 draws, 389 mil triângulos |
| Cidade inteira | — | **5 vistas acima**, todas nas bordas do quarteirão fundador: 312 draws e 451 mil triângulos no pior caso |

A medida vem do Studio em um PC com RTX 3060. Ela não diz nada sobre celular.

## 5. Defeitos encontrados e corrigidos
| Defeito | Correção |
|---|---|
| O guia levava por dentro da torre do portão | A rua do Tramshed passa pelo caminho coberto, que serve nas duas fases |
| Longe da rua, o marcador mirava um ponto adiante dela, às vezes atrás de uma parede. Encontrado ao gravar o vídeo | O guia volta primeiro à rua, no ponto mais próximo |
| Um passageiro esperava a 31 studs da rua mais próxima do guia | Cada morador com quem se fala é um endereço do guia. Um teste novo vai a cada um e volta |
| O marcador cortava nomes longos | A placa acompanha o tamanho do nome |
| A água de Millrace parecia uma rua | Desenho próprio, com margens e ondas |
| O teste de bairro perdia pagamentos longos na conferência | O defeito era do teste, não do jogo: a lista não cabia em um atributo |

## 6. Riscos abertos
| ID | Prioridade | Risco |
|---|---|---|
| GT-001-T1 · GT-005-T1 · GT-004U-T1 | P1 | Celular físico, Data Store real e jogador novo sem instrução: NOT RUN |
| GT-U02A-C1 | P2 | Vistas do quarteirão fundador acima do limite de triângulos |
| GT-U02A-C2 | P2 | Tempo de montagem da cidade em celular: desconhecido |
| GT-U02B-Q1 | P3 | Falha rara no teste do convidado, sem causa provada |

## 7. Vídeo
[Registro](../PROGRESS_VIDEO_LOG.md): tomada única, sem cortes, conduzida por roteiro. Não é um playtest manual.

Quadros da gravação: [a missão começa](gtu02c/errand-begins.jpg), [a missão paga](gtu02c/errand-paid.jpg), [Millrace](gtu02c/millrace.jpg).
