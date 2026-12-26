# GT-002.B — QA do Delivery Loop e do primeiro trecho de Old UPtown

**Data:** 2026-12-26 · **Commit testado:** `80eed8f` · **Ambiente:** Windows 11, Roblox Studio 0.751, RTX 3060, 16 GB

| Build | SHA-256 |
|---|---|
| `build/GravityTown-GT002.rbxlx` | `9cd8954ab87056f075a967c1e6154d263c074824e83ec3065cc556aa4a37bb26` |
| `build/GravityLab.rbxlx` (GT-001, intocada) | `742e16f21eda6091bf090949b2e67fc8693d95693d1ce338aa07de79ebf29054` |

**Resumo:** o loop funciona do começo ao fim no Studio, com dois jogadores e entrada tardia. Nenhum P0 ou P1 aberto no jogo. **Celular físico, gamepad e experiência publicada não foram testados.** Diversão, clareza e beleza dependem da revisão dos criadores.

## 1. Resultados na build entregue
| Verificação | Resultado | Rodadas |
|---|---|---|
| Unitários GT-001 | 33/33 | |
| Unitários GT-002 | 22/22 | |
| Suíte `GT002LOOP` (2 clientes + 1 tardio) | 52/52 | 4 seguidas sem falha depois da correção da seção 4 |
| Suíte `GT002ART` (2 clientes + 1 tardio) | 29/29 | 3 de 3 |
| Suíte `GT001`, regressão com a cidade | 46/46 | 5 de 5 |
| Clone limpo, reconstruído | Hash idêntico | |

A última rodada de cada suíte é do arquivo entregue. As anteriores são de versões de desenvolvimento do mesmo dia. As suítes aceleram o ciclo para 12 s + 9 s; o ciclo real de 60 s + 60 s foi jogado à parte (seção 3).

## 2. Matrizes
### Gravidade (G)
| ID | Resultado | Evidência |
|---|---|---|
| G01–G09, G12–G15 | PASS | Suíte `GT001`, 46/46 |
| G10 avisos e troca | PASS | Vídeo: avisos em 10 s e 5 s e virada nos dois sentidos |
| G11 desktop e toque | PASS no desktop · **NOT RUN no celular físico** | Toque só no simulador do Studio |

### Entregas (D)
| ID | Resultado | Evidência |
|---|---|---|
| D01 aceitar, pegar e entregar | PASS | Só pela interface; saldo 0 → 100 → 240 → 380 |
| D02 entregar sem pickup ou fora do destino | PASS | Seis tipos de recusa verificados; parar no destino não paga |
| D03 entrega repetida ou simultânea | PASS | Cinco pedidos ao mesmo tempo pagam uma vez |
| D04 reset, queda e cancelamento | PASS | Sem pagamento e sem caixa sobrando |
| D05 sair com a carga | PASS, com ressalva | Nada sobra e nada é pago. A volta da **mesma conta** não pôde ser simulada; quem entra começa do zero |
| D06 saldo insuficiente | PASS | Compra recusada, saldo nunca negativo |
| D07 pedidos inválidos | PASS | De 300 pedidos seguidos, 10 respondidos; cliente não consegue se dar o bônus |
| D08 Local em UP e DOWN | PASS | Entregue nas duas fases |
| D09 subir com a carga | PASS | Preso durante a virada, uma caixa, pouso e pagamento |
| D10 retorno por DOWN | PASS | Desce pela abertura; `R` cancela, não encurta |
| D11 com e sem Mk II | PASS | 48,9 → 57,3 studs/s² (×1,17; configurado ×1,15). Velocidade máxima igual: 20,0 |
| D12 câmera e leitura | PASS no desktop · **NOT RUN no celular físico** | Seções 4 e 5 |

### Arte (A)
| ID | Resultado | Evidência |
|---|---|---|
| A01 rebuild | PASS | Hash idêntico; 187/187 malhas nos três clientes |
| A02 fidelidade | PASS do executor | [Antes e depois](gt002/gt001-vs-gt002.jpg). Falta a aprovação dos criadores |
| A03 física com arte | PASS | Regressão 46/46; nenhuma malha sólida |
| A04 carga | PASS | Massa do avatar inalterada, uma caixa por jogador |
| A05 placas e HUD | PASS | 601 quadros por cliente, uma virada, nenhuma diferença |
| A06 dois clientes | PASS | Caixa, cadeado e pulso certos em cada tela, também para o tardio |
| A07 câmera | PASS no desktop | Seção 4 |
| A08 desempenho | PASS no desktop · **NOT RUN no celular** | Seção 3 |
| A09 autoria | PASS | Nenhum upload; GLBs, build do GT-001 e vídeos sem alteração |

## 3. Medidas
**Ritmo, no ciclo real, com rota conduzida por script** (mais rápida que um jogador novo):
| Medida | Valor | Meta do handoff |
|---|---|---|
| Primeira entrega | 3,1 s depois de começar a jogar (melhor caso) | 2–4 min |
| Mk II comprado | 125 s | 5–10 min |
| Ganho na rota do vídeo, com as três entregas | 220 Credits/min | — |
| Voo até Roof 7, sem / com Mk II | 4,85 s / 4,55 s (uma medição de cada no vídeo) | Diferença perceptível |
| Espera por DOWN em Roof 7 | cerca de 45 s para quem sobe logo na virada | Evitar espera ociosa |

O Mk II chega antes da meta. Não mexi nos preços: um jogador real vai demorar mais, e o playtest dirá quanto.

**Desempenho no desktop** (Studio, viewport 1480×832, limite de 60 FPS):
| Vista | Quadro médio | p95 | Triângulos | Draw calls |
|---|---|---|---|---|
| Rua, do portão | 16,67 ms | 17,7 ms | 173 mil | 196 |
| Launch, para cima | 16,67 ms | 17,6 ms | 179 mil | 186 |
| Roof 7 e skyline | 16,66 ms | 17,7 ms | 178 mil | 145 |
| Mirante, para a rua | 16,67 ms | 17,7 ms | 140 mil | 120 |

A cena anterior tinha no máximo 41 mil triângulos. O desktop segura 60 FPS, mas **o celular é o risco principal**. A cidade termina de aparecer entre 7,4 e 8,6 s depois de entrar. Texturas usam 61 MB e malhas, 8 MB.

## 4. Defeitos encontrados e corrigidos
| Defeito | Correção |
|---|---|
| **GT-001-B2:** até 8 s em `Getting ready...` | O servidor republica o relógio com 0,02 s de erro, e não 0,1 s. Entrada tardia em 3,3 s |
| Entrega recusada logo depois do pouso em Roof 7 | O servidor vê o avatar pousar um instante depois do cliente, 3,6 studs mais alto. Agora o alcance dele tem uma margem medida |
| Local rendia 2.173 Credits/min se repetido sem parar | O contrato volta ao quadro na virada seguinte (decisão D-037) |
| Câmera entrava nas lojas, toldos, pilares e portão | Ela para antes deles. O enquadramento escolhido pelo jogador não muda |
| No toque, `CONTRACTS` cobria `BACK TO SAFETY` | Botões separados; conferido em seis aparelhos simulados |

## 5. Toque, só no simulador do Studio
No iPhone 14 simulado, uma entrega Local completa só com toques. Em outros cinco aparelhos (iPhone 7, Galaxy A06 e S25 Ultra, iPad 9 e iPad Pro 13), nenhum botão sobreposto ou fora da tela. Isso **não substitui** o celular físico.

## 6. Pendências
| ID | Sev. | Pendência |
|---|---|---|
| GT-001-T1 | P1 | Celular físico: **NOT RUN**, adiado pelos criadores para o primeiro playtest privado completo. Não está aprovado |
| GT-001-T2 | P2 | Gamepad físico: NOT RUN |
| GT-002-T1 | P1 | Experiência publicada, com internet real: NOT RUN. Exige autorização |
| GT-001-B1 | P2 | Um toque curto pode se perder se o jogo travar naquele instante |
| GT-002-UX1 | P2 | A espera de até 45 s em Roof 7 pode cansar. Precisa de jogadores reais |
| GT-002-V1 | P3 | O relógio do HUD cobre parte do letreiro LAUNCH, e o marcador do destino às vezes passa sobre a placa física |
| GT-002-V2 | P3 | Sem relevo nos materiais, porque isso exige upload. A cidade ainda não tem moradores: NPCs estão fora deste marco |

## 7. Evidências
Capturas reais da build, tiradas do vídeo: [rua](gt002/uptown-street.jpg) · [pickup](gt002/uptown-pickup.jpg) · [âncora na virada](gt002/uptown-launch.jpg) · [subida](gt002/uptown-rise.jpg) · [Roof 7 e skyline](gt002/uptown-roof7.jpg) · [Mk II](gt002/uptown-mk2.jpg) · [GT-001 × GT-002](gt002/gt001-vs-gt002.jpg)

Vídeos: [registro](../PROGRESS_VIDEO_LOG.md). Foram conduzidos por script com as mesmas ações de um jogador: provam que o jogo funciona, não que é fácil ou divertido.

Como repetir tudo: [runbook](../GT-002-RUNBOOK.md#testes).
