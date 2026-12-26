# GT-004-U — QA do primeiro turno (candidato)

**Data:** 2026-12-26 · **Código testado:** `054eac8` · **Ambiente:** Windows 11, Roblox Studio 0.751, RTX 3060, 16 GB
**Estado:** IN_REVIEW. Não aprovado: falta a revisão dos criadores.

| Build | SHA-256 |
|---|---|
| **C** `build/GravityTown-GT004U-preview.rbxlx` | `04995e45d94d51c68f97f6a5eba239a1ce7593accd9d784aef979d6e0b544044` |
| B `build/GravityTown-GTU01-preview.rbxlx` (intocada) | `621f3602a0595168d734b0a6a6f340ce8de5fc469ee32ca84c45e3a607cd83a8` |
| A `build/GravityTown-GT002.rbxlx` (intocada) | `9cd8954ab87056f075a967c1e6154d263c074824e83ec3065cc556aa4a37bb26` |
| `build/GravityLab.rbxlx` (GT-001, intocada) | `742e16f21eda6091bf090949b2e67fc8693d95693d1ce338aa07de79ebf29054` |

**Resumo:** o primeiro turno funciona do começo ao fim no Studio, com o ciclo real de 60 s + 60 s, e as suítes anteriores passam; duas verificações da GT-001 oscilam entre rodadas (seção 1). As vistas mais pesadas usam de 36% a 41% menos draw calls que a build B. Nenhum P0 novo.
**Não foi testado:** celular físico, gamepad, a experiência publicada fora do Studio e jogador novo sem instrução.

## 1. Testes automáticos na build entregue
| Verificação | Resultado |
|---|---|
| Unitários `UnitTest` · `UnitTestGT002` · `UnitTestGTU01` · `UnitTestGT004U` | 33/33 · 22/22 · 16/16 · 24/24 |
| Multicliente `GT004U` (nova) | 37/37 |
| Multicliente `GTU01` | 26/26 |
| Multicliente `GT002ART` | 29/29 |
| Multicliente `GT002LOOP` | 52/52 |
| Multicliente `GT001` | **Instável:** 44/46 e 45/46 nas duas primeiras rodadas, 46/46 nas quatro seguintes |

Nenhum teste antigo foi alterado ou apagado. As suítes antigas leem os objetivos comuns do HUD, então rodam com o turno pulado, como um jogador pode fazer no menu.

**As duas verificações que oscilam na `GT001`:**
- **`G02`, entrada tardia: falhou em uma de seis rodadas.** O teste lê o relógio do cliente recém-chegado antes de o Roblox sincronizá-lo. A build B também falhou nela, em uma de três rodadas. O relógio que o jogador vê foi corrigido (seção 6) e tem verificação própria na `GT004U`.
- **`G04`, direção no ar gradual: falhou em duas de seis rodadas.** O maior salto entre duas leituras foi de 4,38 studs/s, e o limite é 4. Nas outras quatro, e nas três da build B, foi 3,38. O código de movimento é o mesmo da build B. Causa provável, **não provada**: o servidor aplicou vários comandos atrasados em um só quadro.

Tornar as duas confiáveis está no backlog como GT-001-Q1.

**O que a suíte `GT004U` cobre:** dois jogadores em passos diferentes e um terceiro que entra tarde; pular e retomar; entrega fora de ordem; doze pedidos seguidos da mesma recompensa; morte com carga; `Back to Safety`; olhar interrompido; níveis gráficos sem efeito nos colisores; cidade sem malhas; relógio da cidade sem nenhum desvio. As suítes antigas cobrem contrato de outro jogador, distância errada, pedido inválido e pagamento duplicado.

**Defeitos do meu próprio teste, corrigidos antes desta rodada:** posição errada junto à grade de Launch, e a cena de chegada que começava para quem já estava andando. O segundo era também um defeito do jogo.

## 2. O turno no ciclo real
Percorrido por script com as mesmas ações de um jogador. É o melhor caso, **não** o tempo de alguém novo.

| Marco | Tempo desde a entrada |
|---|---|
| Cidade montada | 6,0 s |
| Controle depois da cena de chegada (qualquer passo a encerra antes) | 13,3 s |
| Primeira entrega | 19,1 s |
| Leu o relógio da torre | 36,2 s |
| Pendurado no anel quando a gravidade virou | 60,0 s |
| Fresh Fruit entregue em UP, sem sair dos telhados | 89,4 s |
| Mk II comprado | 92,9 s |
| Entrega em Roof 7 | 101,2 s |
| Return entregue, `First shift complete` | 125,2 s |

- **Ganho:** 320 Credits e 7 Rep no fim, já descontados os 300 do Mk II. O turno não paga nada a mais.
- **A outra subida**, esperar a virada seguinte segurando a grade de Launch, é coberta pela suíte com o ciclo acelerado; não a percorri inteira no ciclo real.
- **Tempo parado:** cerca de 22 s no anel, só para quem escolhe esperar a virada. Prender-se com mais de 22 s pela frente já conclui a lição.
- **Meta de 5 a 8 minutos para um jogador novo:** NOT RUN. Precisa de alguém que nunca viu o jogo.

## 3. Desempenho: antes e depois
Mesmo computador, mesmas câmeras, viewport 1480×832, nível gráfico máximo do Studio.

| Vista | Draw calls B → C | Triângulos B → C | Draw calls de sombra B → C | p50 / p95 em C |
|---|---|---|---|---|
| Vista aérea | 499 → 292 (**−41%**) | 374 → 375 mil | 1023 → 746 | 16,7 / 17,6 ms |
| Portão leste | 431 → 275 (**−36%**) | 328 → 318 mil | 1070 → 788 | 16,6 / 17,8 ms |
| Rua, do ponto de chegada | 405 → 254 (**−37%**) | 306 → 309 mil | 1114 → 841 | 16,6 / 17,6 ms |
| Praça para a rua | 362 → 280 (−23%) | 365 → 365 mil | 1119 → 835 | 16,6 / 17,7 ms |
| Mirante para baixo | 349 → 269 (−23%) | 367 → 378 mil | 1108 → 802 | 16,7 / 17,7 ms |
| Rua para a praça | 333 → 176 (−47%) | 252 → 248 mil | 1107 → 808 | 16,7 / 17,6 ms |
| Pátio | 322 → 175 (−46%) | 247 → 252 mil | 1044 → 774 | 16,7 / 17,4 ms |
| Tinker Row | 284 → 172 (−39%) | 229 → 226 mil | 1102 → 826 | 16,6 / 17,9 ms |
| Roof 7 | 209 → 108 (−48%) | 179 → 192 mil | 1009 → 707 | 16,6 / 17,3 ms |
| Mercado | 110 → 84 (−24%) | 152 → 149 mil | 849 → 632 | 16,7 / 17,5 ms |

A meta era 20% a menos nas vistas pesadas, sem perda de perto. **Os triângulos quase não mudaram:** a economia pagou o horizonte novo, o bonde e os sinais.

| Outras medidas | B | C |
|---|---|---|
| CPU de desenho por quadro | 3,4 a 3,7 ms | 3,2 a 3,6 ms |
| GPU por quadro | 5,0 a 6,4 ms | 5,1 a 5,7 ms |
| Malhas / texturas | 8 / 68 MB | 8 / 72 MB |
| Memória total, com o Studio | 2.861 MB | 2.949 MB |
| Cidade montada | 6,6 s | 6,2 s |

A build A, com só uma rua, usava 140 a 179 mil triângulos e 120 a 196 draw calls nas suas próprias câmeras ([QA](GT-002B-QA.md)).

**Níveis gráficos.** `LOW` tira as sombras dos prédios: de 700 a 850 draw calls de sombra para menos de 100. Em `BALANCED` e `HIGH` a cidade é quase a mesma; a diferença está nas miudezas distantes, nos lampiões e no vapor.

**De onde veio a economia:** materiais parecidos viraram uma malha só, miudezas só aparecem de perto, e as três placas de aletas perderam 144 cantos arredondados que custavam um desenho cada.

## 4. Celular emulado
> **Emulação no Studio, no mesmo computador.** Vale para o tamanho da tela e o toque. Não diz nada sobre FPS, memória ou calor de um aparelho.

Galaxy A06 simulado, 640×360 e 360×640, nível gráfico 4 do motor, onde o Roblox não desenha sombras.

| Vista | Draw calls B → C | GPU do computador em C |
|---|---|---|
| Rua, do ponto de chegada | 403 → 255 | 2,4 ms |
| Praça para a rua | 357 → 284 | 2,8 ms |
| Roof 7 | 204 → 106 | 1,7 ms |
| Vista aérea | 502 → 292 | 2,9 ms |

| Verificação | Resultado |
|---|---|
| Turno completo com HUD de toque, deitado e em pé, girando no meio | PASS, por script |
| Relógio, cartão, falas e avisos sem se cobrir | PASS nas duas orientações |
| Contagem inteira visível em pé | PASS depois da correção (seção 6) |
| Luz corrigida quando o motor não desenha sombras | PASS, automática |
| Quadro de contratos aberto, deitado | Cobre metade do botão `HOLD ON` (GT-004U-V1) |
| Etiqueta do destino, deitado | Pode passar sobre `BACK TO SAFETY` (GT-004U-V2) |
| 30 FPS e p95 até 33,3 ms em aparelho físico | **NOT RUN** |

## 5. Sem permissão para malhas geradas
No jogo publicado, o Roblox bloqueia `EditableMesh` até o dono da experiência ativar "Enable Mesh / Image APIs". Preparei a **versão simples** da cidade para esse caso: os colisores aparecem com cores lisas, junto com placas, anéis e caixas. A suíte põe um cliente nesse modo e ele entrega e recebe normalmente. [Como fica](gt004u/plain-town.jpg).

**Confirmado na experiência privada (26/12).** Abri no Studio a versão publicada da build C, com a permissão desligada. O Roblox recusou as malhas (`EditableMesh is not accessible`), a versão simples apareceu em 2,3 s, e o relógio, o HUD e o primeiro passo do turno apareceram. Não percorri o turno inteiro ali, e ainda não é um teste em servidor real.

## 6. Defeitos encontrados e corrigidos
| Defeito | Correção |
|---|---|
| Quem voltava à praça em UP ficava ilhado sob o toldo da torre | Passagem ao lado do balcão e checkpoint ali |
| Em pé no celular, a contagem perdia o último dígito | O texto encolhe até caber; há teste até 320 px |
| Imagem lavada nos níveis gráficos baixos | A luz acompanha a falta de sombras |
| Se uma malha falhasse, sobraria uma parede invisível | Só aquela peça aparece na versão simples |
| A cena de chegada começava para quem já andava | Só começa para quem está parado |
| A bandeira de Roof 7 cobria a placa da volta | Sinaleiro em outro pilar |
| Lampiões acesos demais de dia | Só o pé do vidro brilha |
| O agradecimento de quem recebe a caixa sumia atrás da fala seguinte | A fala do passo termina com ele; o agradecimento fica |
| Quem entrava com o servidor em andamento via uma contagem errada por até 1,6 s, com os controles ainda travados. Existia desde o GT-001 | O relógio exibido segue o do servidor até o do cliente alcançar |
| A caixa de vidro do pátio duplicava a imagem no canto (GT-U01-V1) | Mesmo material dos vidros da galeria |

## 7. Limites conhecidos
| ID | Sev. | Limite |
|---|---|---|
| GT-U01-T1 | P1 | Celular físico: NOT RUN |
| GT-004U-P1 | P1 | A cidade completa publicada depende da permissão do dono |
| GT-004U-T1 | P1 | Jogador novo de verdade: NOT RUN |
| GT-U01-T2 | P1 | Experiência publicada e internet real: NOT RUN. O place privado já existe |
| GT-U01-B1 | P2 | O Mk II sai cedo no melhor caso. Preço mantido em 300 |
| GT-001-Q1 | P3 | Duas verificações da suíte `GT001` oscilam entre rodadas (seção 1) |
| GT-004U-V1 | P3 | No celular deitado, o quadro aberto cobre metade do `HOLD ON`. Todo balcão é zona segura |
| GT-004U-V2 | P3 | No celular deitado, a etiqueta do destino pode passar por cima de `BACK TO SAFETY` |
| GT-U01-V3 | P3 | O relógio do HUD ainda cobre parte de alguns letreiros altos |
| GT-U01-S1 | P3 | Sem som: todo áudio exige upload. [Plano pronto](../GT-004U-RUNBOOK.md#som) |

## 8. Referências abertas e o que virou jogo
| Imagem | O que vi | No jogo | Diferença para a build B |
|---|---|---|---|
| REF-U01 | Salão de ferro verde com bonde sobre trilhos de latão; bairros em várias alturas, torres de elevador, ponte longa, capital branca, névoa | Bonde e terminal leste; bairros sobre arcos em alturas diferentes, elevadores, capital e neblina no vale | O horizonte eram anéis de casas iguais |
| VHS-01B | Placa de boas-vindas com relógio sobre o arco; rede com nervuras | `WELCOME TO UPTOWN` no portão, relógio de rua visível da chegada | O portão dizia só `OLD UPTOWN` |
| VHS-04B | Torres treliçadas, relógio grande, `VERTICAL DELIVERIES` | Mastros treliçados e poste com os contratos reais | Não havia horários na rua |
| VHS-04C | Gancho no corrimão de cobre, placa `VISITOR` | Suporte de cintos na chegada e estação de visitantes na praça | Só os anéis |
| VHS-02A, 02C | Caixa `ROOF 7`, trava `LOCKED` | Caixa e trava continuam no primeiro contrato | — |
| VHS-04A, 03C | Café, elevador, cidade longa e enevoada | Vista guiada de Roof 7 | O jogador podia não olhar para lá |
| REF-005 | Caixotes com cintas e cantoneiras de latão | Caixotes do pátio | Caixas lisas |
| REF-008 Q1, Q3, Q4 | Placas nos anéis, rede com borda de corda, faixa de lançamento | Placas `CLIP IN`, redes redesenhadas | Anéis sem instrução |

As pranchas são conceitos, não prova de jogo. Da biblioteca UPtown entraram VisitorsRack, DeliverySchedulePost, RailSignaler, VisitorAnchorStation, ClipInRailSign, MarketBasket, Newspaper e StationSignsA. Textos falsos, como `BEFORE SIX` e os horários, foram trocados por informação verdadeira. Nenhum upload.

## 9. Próximo passo
1. **Testar no celular antes de construir mais.** O place privado já existe; faltam a permissão de GT-004U-P1, que só o dono ativa, e o [roteiro no aparelho](../GT-004U-RUNBOOK.md#teste-no-celular).
2. **Um jogador que nunca viu o jogo**, em silêncio, pelo [playtest de 8 minutos](../GT-004U-RUNBOOK.md#playtest-de-8-minutos).
3. **Som próprio** e salvar o progresso (GT-005). O Upper District só depois disso.

## 10. Evidências
Mesma câmera nas três builds: [chegada, rua e Roof 7](gt004u/a-b-c.jpg) · [portão, praça e horizonte, B e C](gt004u/b-c.jpg)
O turno: [chegada](gt004u/shift-arrival.jpg) · [relógio](gt004u/shift-clock.jpg) · [anel na virada](gt004u/shift-ring.jpg) · [mercado em UP](gt004u/shift-market-up.jpg) · [subida](gt004u/shift-climb.jpg) · [Roof 7](gt004u/shift-roof7.jpg)
**Celular emulado:** [deitado](gt004u/emulated-phone-landscape.jpg) · [em pé](gt004u/emulated-phone-portrait.jpg)

O [vídeo](../PROGRESS_VIDEO_LOG.md) foi conduzido por script com as mesmas ações de um jogador. Prova que funciona, não que é claro ou divertido.

Como repetir: [runbook](../GT-004U-RUNBOOK.md#testes).
