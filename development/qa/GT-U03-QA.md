# GT-U03 — QA de Hanging Gardens (build H, candidata local)

**Data:** 2026-12-26 · **Código testado:** `4031b4c` · **Ambiente:** Windows 11, Roblox Studio 0.751, RTX 3060, 16 GB
**Estado:** IN_REVIEW, candidata local. **Não publicada.** Com ela, o distrito dos jardins existe inteiro, ligado ao Upper District por duas colunas.

| Build | SHA-256 |
|---|---|
| **H** `build/GravityTown-GTU03-preview.rbxlx` | `0f64deae6ba1933ac8180a642a33ee4b958db76a951e3f78722adf9da4f63954` |
| as anteriores e `GravityLab` (intocadas) | [manifesto](../../build/BUILD_MANIFEST.md) |

**NOT RUN, e sem aprovação:** celular físico · Data Store real · gamepad · experiência publicada · jogador novo sem instrução.

## 1. O que dá para fazer agora
| Bairro | Entradas | Trabalho | Missão | Atalho da gravidade |
|---|---|---|---|---|
| Glasshouse Terraces | da Roofline, pelo Vine Lift; de Apothecary Walk; de Waterstair | Seedlings, Winter Seed, Potted Herbs | The Sleeping Orchid | Vine Lift |
| Apothecary Walk | de Kite Green, pelo Herb Lift; de Glasshouse Terraces | Tincture, Wind Cure | Three Simples | Herb Lift |
| Waterstair | de Glasshouse Terraces, por Water Steps e pela Cascade | Lamp Oil, Water Book, Spring Water | An Inch Missing | The Cascade |

- **Duas rotas para os jardins:** Vine Lift, da Roofline, e Herb Lift, de Kite Green. Com elas, Kite Green deixa de ser ponta e o Upper District e os jardins formam um circuito.
- **Água e plantas:** estufas, terraços de pedra, bacias, comportas e passarelas de vidro vêm das mesmas peças para todos os bairros. As plantas ficam fora das ruas e não cobrem anéis.
- **High Line** aparece com portão fechado e placa. Ela não existe ainda.

## 2. Testes automáticos
| Verificação | Resultado |
|---|---|
| Unitários | 162 de 162 |
| `WARD GLASSHOUSE_TERRACES` · `WARD APOTHECARY_WALK` · `WARD WATERSTAIR` | 44 de 44 · 36 de 36 · 42 de 42 |
| `TOUR`, todos os bairros abertos a pé | 29 de 29: dez bairros visitados em 345 s, sem recuperação |
| `GT005` · `GT004U` · `GTU01` | 35 de 35 · 37 de 37 em três de cinco rodadas, 31 de 37 nas outras duas (GT-004U-Q1, seção 6) · 26 de 26 |
| `GT002LOOP` · `GT002ART` · `GT001` · `TAPS` | 52 de 52 · 29 de 29 · 46 de 46 · 8 de 8 |

A suíte `WARD` usa dois clientes e um terceiro que entra tarde. Ela cobre recusa sem licença ou de longe, pagamento único com pedidos repetidos, mensagens malformadas, missões passo a passo, caminhada de ponta a ponta sem recuperação, pontos de borda com a gravidade virando no meio e retorno ao checkpoint do bairro a partir do ponto mais distante. A suíte `TOUR` leva um entregador a pé a cada bairro aberto e de volta ao começo.

## 3. Entregas medidas, a pé e seguindo o guia
| Contrato | Tempo | Paga |
|---|---:|---:|
| Seedlings, da Roofline a Glasshouse | 19 s | 160 Cr |
| Winter Seed | 19 s | 90 Cr |
| Potted Herbs, de Glasshouse a Apothecary Walk | 17 s | 90 Cr |
| Tincture | 10 s | 70 Cr |
| Wind Cure, de Apothecary Walk a Kite Green | 30 s | 170 Cr |
| Lamp Oil, de Glasshouse a Waterstair | 28 s | 150 Cr |
| Water Book | 14 s | 90 Cr |
| Spring Water, de Waterstair a Apothecary Walk | 38 s | 240 Cr |

Nenhuma precisou de recuperação. O marcador nunca se afastou mais de 1 stud do caminho mais curto.

## 4. Custo de desenho
1.480 vistas ao nível dos olhos em dez bairros, qualidade HIGH, limite de 300 desenhos e 400 mil triângulos.

| Bairro | Vistas | Média de desenhos | Pior vista |
|---|---:|---:|---|
| Glasshouse Terraces | 232 | 79 | 229 desenhos · 331,9 mil triângulos |
| Apothecary Walk | 192 | 72 | 190 desenhos · 293,3 mil triângulos |
| Waterstair | 120 | 83 | 220 desenhos · 249,6 mil triângulos |

Nenhuma vista dos três bairros novos passou do limite. Cinco vistas da cidade passaram, todas voltadas para o quarteirão fundador (GT-U02A-C1); a pior tem 310 desenhos e 449,5 mil triângulos. Uma sexta, em Tanner's Steps, marcou 385 desenhos na varredura e 249, estáveis por 8 s, quando medida parada: foi um pico de passagem.

A medida foi feita antes da última correção da câmera, que só marca paredes já existentes e não acrescenta desenho.

## 5. Defeitos encontrados e corrigidos
| Defeito | Correção |
|---|---|
| No portão entre dois bairros, o guia podia mirar o lugar onde o jogador já estava, e ele parava | O guia pula os cantos em que o jogador já pisa |
| A escada entre Glasshouse e Waterstair ficava fora dos limites de Waterstair, e o guia mandava ir e voltar | Limites corrigidos. O verificador de plantas agora exige que toda rua esteja dentro do próprio bairro |
| Quatro anéis e a ponta de um corrimão ficavam na rua, nas colunas dos jardins | Anéis recuados e portão medido mais para dentro da estação |
| **Câmera atrás da parede dos fundos** em salas com balcão: a tela inteira virava parede. Um erro de arredondamento deixava parte das paredes sem segurar a câmera. Existe também nas builds E, F e G | Regra corrigida na origem. Um teste novo olha ao redor de todos os balcões da cidade: acusava 54 casos no mapa antigo e nenhum neste |
| Uma rodada de `TAPS` deu 6 de 8: toques de um quadro não seguraram o anel | Causa provável: o teste contava como perdido um toque que o próprio motor não registrou. Em nove rodadas seguintes houve de 0 a 3 desses toques, e nenhum toque registrado se perdeu. Agora o teste separa os dois casos, como a parte principal da suíte já fazia. Depois disso, uma rodada em seis ainda falhou no toque de `BACK TO SAFETY`, pelo mesmo motivo, e essa parte recebeu a mesma separação |
| Uma rodada de `WARD GLASSHOUSE_TERRACES` deu 43 de 44: o teste de recusa de longe começou com o jogador ainda no balcão | O teste agora se afasta antes de pedir |

## 6. Riscos abertos
| ID | Prioridade | Risco |
|---|---|---|
| GT-001-T1 · GT-005-T1 · GT-004U-T1 | P1 | Celular físico, Data Store real e jogador novo sem instrução: NOT RUN |
| GT-U02A-C1 | P2 | Vistas do quarteirão fundador acima do limite de triângulos |
| GT-U02A-C2 | P2 | Tempo de montagem da cidade em celular: desconhecido |
| GT-U02B-Q1 | P3 | Falha rara no teste do convidado, sem causa provada |
| GT-U03-Q1 | P3 | O avatar cobre a câmera por meio segundo em cada patamar das torres. Previsto para a build I |
| GT-004U-Q1 | P2 | Dois jogadores que chegam juntos podem começar um em cima do outro, porque os avatares colidem entre si. O de cima cai ao andar e o botão do balcão não responde durante a queda. Em duas de cinco rodadas de `GT004U` isso derrubou os seis testes do segundo jogador. Correção prevista para a build I |

## 7. Vídeo
[Registro](../PROGRESS_VIDEO_LOG.md): tomada única, sem cortes, conduzida por roteiro. Não é um playtest manual.

| Glasshouse Terraces, logo depois da subida | O passeio da Nursery | A entrada de Waterstair |
|---|---|---|
| ![Glasshouse](gtu03/glasshouse-landing.jpg) | ![Nursery](gtu03/nursery-walk.jpg) | ![Waterstair](gtu03/water-steps.jpg) |

| A queda pela Cascade | O balcão do Stillhouse |
|---|---|
| ![Cascade](gtu03/cascade-down.jpg) | ![Stillhouse](gtu03/stillhouse-counter.jpg) |
