# Relatório da noite — GT-002.B e GT-U01

**2026-12-26 · Para a revisão dos criadores.** As duas etapas estão jogáveis no Studio e guardadas em builds separadas. Nenhuma está aprovada: isso é decisão de vocês. Nada foi publicado, enviado ao Roblox ou mesclado na `main`.

## Baixar e jogar
| Etapa | Build | O que é |
|---|---|---|
| **B — GT-U01** (comece por aqui) | [GravityTown-GTU01-preview.rbxlx](https://github.com/guisamoia1-ui/GRAVITYTOWN/raw/feature/gt-u01-old-uptown/build/GravityTown-GTU01-preview.rbxlx) · 21,7 MB | O quarteirão de Old UPtown, com cinco contratos |
| **A — GT-002.B** | [GravityTown-GT002.rbxlx](https://github.com/guisamoia1-ui/GRAVITYTOWN/raw/gt-002b-checkpoint-a/build/GravityTown-GT002.rbxlx) · 12,8 MB | O loop de entregas e a primeira rua |

Baixe, abra no Roblox Studio e aperte **F5**.

**Vídeos:** [GT-U01, 2 min 42 s](../../progress-videos/2026-12-26_GT-U01_89699bc_v01_old-uptown-block.mp4) · [GT-002.B, entregas](../../progress-videos/2026-12-26_GT-002_80eed8f_v01_delivery-loop.mp4) · [GT-002.B, dois jogadores](../../progress-videos/2026-12-26_GT-002_80eed8f_v01_two-couriers.mp4)

![Mesmas câmeras: GT-002.B à esquerda, GT-U01 à direita](gtu01/gt002b-vs-gtu01.jpg)

## O que mudou durante a noite
- **Lugar:** praça com torre do relógio, mercado, galeria de vidro, rua de oficinas, terraço, jardim coberto e ponte até o mirante.
- **Regra nova:** coberto é seguro. Dá para trabalhar no térreo mesmo com a gravidade invertida, só por baixo dos telhados.
- **Trabalho:** dois contratos locais novos, no guardião da torre e no mercado do Pip.
- **Vida:** quinze moradores, um corgi, vapor, dirigível, e um sino que balança antes da virada.
- **Preservado:** relógio de 60 s, física, âncoras e os três contratos do GT-002.B.

## Playtest de 5 minutos
1. Entregue o **Local** e depois **Clock Parts**, na torre.
2. No mercado, pegue **Fresh Fruit** e leve à Mara durante UP, sem sair de baixo dos telhados.
3. Suba a **Roof 7** e atravesse a ponte até o mirante.
4. Na praça, segure um anel, espere UP e solte. A rede segura você.
5. Passeie por Tinker Row e pelo pátio. Algum lugar parece vazio?

Teclas e detalhes no [runbook](../GT-U01-RUNBOOK.md).

## Estado verdadeiro
| Verificação | A — GT-002.B | B — GT-U01 |
|---|---|---|
| Testes unitários | PASS 55/55 | PASS 71/71 |
| Gravidade e âncoras, 2 clientes + 1 tardio | PASS 46/46 | PASS 46/46 |
| Entregas, pagamento e fraude | PASS 52/52 | PASS 52/52 |
| Arte montada em todos os clientes | PASS 29/29 | PASS 29/29 |
| Quarteirão: caminhos, contratos, rede, mirante | não se aplica | PASS 26/26 |
| Desktop a 60 FPS | PASS | PASS, 9 vistas |
| Celular físico | **NOT RUN** | **NOT RUN** |
| Gamepad físico | **NOT RUN** | **NOT RUN** |
| Experiência publicada, internet real | **NOT RUN** | **NOT RUN** |
| Playtest manual por uma pessoa | **NOT RUN** | **NOT RUN** |
| Aprovação dos criadores | pendente | pendente |

Os vídeos e testes foram conduzidos por script. Eles provam que o jogo funciona, não que é claro ou divertido.

## Problemas abertos
| Prioridade | Problema | Como ver |
|---|---|---|
| P1 | Celular nunca testado, e a cena tem o dobro da geometria de A | Exige aparelho e place privado |
| P2 | O Mk II sai em 51 s no melhor caso | Faça os três contratos locais logo ao entrar |
| P2 | Espera de até 45 s em Roof 7 para quem sobe logo na virada. O mirante dá o que fazer, mas não encurta | Suba assim que UP começar |
| P2 | Um toque curto pode se perder se o jogo travar naquele instante | Raro; [repro no GT-001](GT-001-QA.md) |
| P3 | O vidro na entrada norte da galeria duplica a imagem de lado | Olhe para a rua pela galeria, perto da Dispatch |
| P3 | Do spawn só aparece a base da torre | Ande de 12 a 24 studs pela rua |
| P3 | O relógio do HUD cobre letreiros altos; materiais sem relevo; nenhum som | Visível em toda a cidade |

Nenhum P0 conhecido.

## Onde está cada coisa
| | A — GT-002.B | B — GT-U01 |
|---|---|---|
| Branch | `feature/gt-002-execution-ready` | `feature/gt-u01-old-uptown` |
| Pull request | [PR 6](https://github.com/guisamoia1-ui/GRAVITYTOWN/pull/6), rascunho aberto | [PR 7](https://github.com/guisamoia1-ui/GRAVITYTOWN/pull/7), aberto, com base no PR 6 |
| Ponto fixo | tag `gt-002b-checkpoint-a` | tag `gt-u01-checkpoint-b`; código em `89699bc` |
| SHA-256 da build | `9cd8954a…37bb26` | `621f3602…cd83a8` |
| QA | [GT-002B-QA](GT-002B-QA.md) | [GT-U01-QA](GT-U01-QA.md) |

## O que preciso de vocês
1. **Joguem B** e digam se o quarteirão está no caminho certo.
2. **Autorizam um place privado** para testar no celular? É o maior risco hoje.
3. **O Mk II fica a 300 Credits** até um jogador real testar?

O próximo passo está [planejado, não iniciado](../GT-NEXT-UPTOWN-BRIEF.md): primeiro turno guiado no quarteirão atual, sem distrito novo.
