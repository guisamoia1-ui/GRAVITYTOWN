# GT-U02.C — QA de Tramshed e Millrace (build G, candidata local)

**Data:** 2026-12-26 · **Código testado:** `@@CODE@@` · **Ambiente:** Windows 11, Roblox Studio 0.751, RTX 3060, 16 GB
**Estado:** IN_REVIEW, candidata local. **Não publicada.** Com ela, os quatro bairros de Old Uptown existem e pagam trabalho.

| Build | SHA-256 |
|---|---|
| **G** `build/GravityTown-GTU02C-preview.rbxlx` | `@@HASH@@` |
| A a F e `GravityLab` (intocadas) | [manifesto](../../build/BUILD_MANIFEST.md) |

**NOT RUN, e sem aprovação:** celular físico · Data Store real · gamepad · experiência publicada · jogador novo sem instrução.

## 1. O que dá para fazer agora
| Bairro | Entradas | Trabalho | Missões | Atalho da gravidade |
|---|---|---|---|---|
| Tramshed | de Clockgate | Morning Sort, Signal Lamps, Seven Parcels, Axle | The Late Eleven, A Parcel Without an Address | o elevador da oficina |
| Millrace | de Clockgate, pela Mill Stair | Grain, Broken Paddle, Mill Flour | The Quiet Wheel | The Sluice |

- **Rotas por mais de um bairro:** Axle vai da oficina de bondes até Millrace. Mill Flour sobe do moinho à padaria de Chimney Row.
- **Missões são gente com um pedido.** Quem tem uma mostra um marcador, conversa, pede algo e paga uma vez. O passo e o fim ficam salvos com o progresso.

## 2. Sistema de missões
Uma missão é uma lista de passos no módulo do bairro: falar com alguém ou concluir um contrato. O sistema é um só.

- O servidor avança e paga; o cliente só mostra. Falar de longe, fora de ordem ou com quem não é da vez não faz nada.
- O progresso é um número por missão, com versão no nome. Repetir o último passo não paga de novo.
- Um arquivo salvo antigo, sem missões, continua válido.

## 3. Testes automáticos
| Verificação | Resultado |
|---|---|
| Unitários | @@UNITS@@ |
| `WARD TRAMSHED` · `WARD MILLRACE` | @@WARDS@@ |
| `GT005` · `GT004U` · `GTU01` | @@REG1@@ |
| `GT002LOOP` · `GT002ART` · `GT001` · `TAPS` | @@REG2@@ |

## 4. Entregas medidas, a pé e seguindo o guia
@@TIMES@@

## 5. Custo de desenho
@@COST@@

## 6. Defeitos encontrados e corrigidos
@@FIXES@@

## 7. Riscos abertos
| ID | Prioridade | Risco |
|---|---|---|
| GT-001-T1 · GT-005-T1 · GT-004U-T1 | P1 | Celular físico, Data Store real e jogador novo sem instrução: NOT RUN |
| GT-U02A-C1 | P2 | Vistas da ponta oeste do quarteirão fundador acima do limite de triângulos |
| GT-U02B-Q1 | P3 | Falha rara no teste do convidado, sem causa provada |

## 8. Vídeo
[Registro](../PROGRESS_VIDEO_LOG.md): tomada única, sem cortes, conduzida por roteiro. Não é um playtest manual.
