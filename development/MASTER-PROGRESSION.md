# MASTER-PROGRESSION — GRAVITYTOWN, MASTER HANDOFF 03

> Registro vivo. Quando o criador disser **“Execute a próxima etapa do MASTER HANDOFF 03”**, leia esta página, confirme o HEAD e execute **só** a próxima etapa elegível. Nenhuma linha vira PASS sem prova.

| | |
|---|---|
| **Próxima etapa elegível** | **nenhuma.** A S07 só abre com a aprovação da Ilha 1 e um despacho |
| Comando | primeiro, aprovar a Ilha 1, com o commit `414b42f` e a data; depois, o despacho da S07 |
| Gate humano da Ilha 1 | **WAITING-HUMAN** desde 01/01/2027, agora sobre a S06.1, código `414b42f`. A S06 não foi aprovada: virou a base da reforma. Só o criador aprova |
| Autorizado até agora | S00 e S01, em 31/12/2026; **S02 a S06 em sequência, em 01/01/2027**, com parada obrigatória na S06; **S06.1 inteira (A a D), em 01/01/2027** |
| Plano | [PROMPT-MASTER-03](https://github.com/guisamoia1-ui/GRAVITYTOWN/blob/24af414e5a1c98d129cc9cd28ec1191787e2f1ee/references/visual-atlas/GT-MASTER-HANDOFF/PROMPT-MASTER-03.md), commit `24af414e5a1c98d129cc9cd28ec1191787e2f1ee`. A branch de direção não é base de código |
| Branch do jogo | `feature/gt-m03-s061-island-one-final-standard`, saída de `feature/gt-m03-s06-island-gate` em `2ee9d37` |
| Melhor candidata | `build/GravityTown-GTM03S061-preview.zip`, código `414b42f` |
| Última alteração | 01/01/2027 |

**Estados:** PENDING · RUNNING · PARTIAL · BLOCKED · FAIL · NOT RUN · PASS · ADOPTED/PASS · WAITING-HUMAN · SKIPPED-AUTHORIZED · LOCKED · CONCEPT.
**Regras que não mudam:** uma etapa por comando; P0 ou P1 crítico bloqueia a seguinte; sem publicar, sem merge na main, sem gasto; Ilha 2 só com aprovação explícita da Ilha 1.

## Etapas
| Etapa | Estado | Candidata · commit · QA | Falta |
|---|---|---|---|
| **S00** diagnóstico e acabamento | **PASS técnico; arte WAITING-HUMAN** | `GTM03S00` · `abfed41` · [QA](qa/GT-M03-S00-QA.md) | o olhar dos criadores; celular NOT RUN |
| **S01** primeira inversão, estabilizador, áudio, poses | **PASS técnico; som PARTIAL; arte e som WAITING-HUMAN** | `GTM03S01` · `7583b5c` · [QA](qa/GT-M03-S01-QA.md) | ouvir os oito candidatos e autorizar o envio; fone, celular e pessoa jogando NOT RUN |
| **S02** piloto das SkyLines | **PASS técnico; som PARTIAL; arte e diversão WAITING-HUMAN** | `GTM03S02` · `ea1070e` · [QA](qa/GT-M03-S02-QA.md) | pessoa jogando, celular de verdade e 3 ou mais na linha NOT RUN |
| **S03** combate, Driftlings, Training Guardian | **PASS técnico; som PARTIAL; arte e diversão WAITING-HUMAN** | `GTM03S03` · `293ea5b` · [QA](qa/GT-M03-S03-QA.md) | grupo de 3 e 4, celular e pessoa jogando NOT RUN |
| **S04** mundo vivo, lugares, Pulso Orbital | **PASS técnico; som PARTIAL; arte e diversão WAITING-HUMAN** | `GTM03S04` · `1f02c3f` · [QA](qa/GT-M03-S04-QA.md) | Pulso com 3 e 4, celular e pessoa jogando NOT RUN |
| **S05** Instituto, NPCs, índice, progressão | **PASS técnico; som PARTIAL; arte e diversão WAITING-HUMAN** | `GTM03S05` · `b911b3a` · [QA](qa/GT-M03-S05-QA.md) | celular de verdade, grupo de 3 e 4 e pessoa jogando NOT RUN |
| **S06** gate da Ilha 1 | **PASS técnico; não aprovada**, seguida pela S06.1 | `GTM03S06` · `3115aca` · [QA](qa/GT-M03-S06-QA.md) | — |
| **S06.1** Capital Viva, reforma definitiva da Ilha 1 | **PASS técnico, da A à D; som PARTIAL; gate WAITING-HUMAN** | `GTM03S061` · A `12daa5b`, B `191da30`, C `748e877`, D `414b42f` · [QA](qa/GT-M03-S061-QA.md) | **avaliação do criador**; novato jogando, celular de verdade e grupo de 3 e 4 NOT RUN |
| **S07** Verdant Crown, a–e | LOCKED | — | Ilha 1 aprovada e despacho explícito |
| **S08** Azure Sanctum, a–e | LOCKED | — | Ilha 2 aprovada e despacho |
| **S09** Sunfall, a–e | LOCKED | — | Ilha 3 aprovada e despacho |
| **S10** Tempest Veil, a–e | LOCKED | — | Ilha 4 aprovada e despacho |
| **S11** Frostveil, a–e | LOCKED | — | Ilha 5 aprovada e despacho |
| **S12** Meridian | CONCEPT | — | confirmar se existe |
| **S13** Downtown, a–e | LOCKED | — | opção separada do criador |

## Inventário do Prompt 2 (GT-RESET-03)
O que já existe e não se refaz. Provas no [QA da GT-RESET-03](qa/GT-RESET-03-QA.md), salvo outra indicação.

| Tarefa | Estado | Prova | O que sobra, e para onde vai |
|---|---|---|---|
| A1 massas, escala, chegada, Coração | ADOPTED, PARTIAL na arte | três massas, [mapa A–F](qa/GT-M03-S00-QA.md#mapa-af-ida-e-volta), folha de comparação | portal novo na S06.1; da chegada se vê a cúpula: gosto do criador |
| A2 arquitetura e materiais | ADOPTED, PARTIAL | modelos próprios; S00 refez piso, pedra e arcada; S06.1 refez rocha, casas e vegetação | gosto: criador |
| A2 galeria inferior | ADOPTED/PASS | descida, travessia, mapa antigo e volta, também com a gravidade para cima | nome próprio: criador |
| A2 navio de casco liso (C03) | ADOPTED como está | o navio com balão combina com a prancha GT-P03-ART-01 | nada |
| A3 céu e luz | ADOPTED; refeitos em parte na S00 | fotos da S00 | gosto: criador |
| B1 câmara que monta só o treino pedido | ADOPTED/PASS | `LIVING` 31/31 | Resistência, Precisão, Força e Domínio: PROPOSED |
| B2 sessão por pessoa, servidor valida | ADOPTED/PASS com 2 jogadores | `LIVING` | 3 e 4 jogadores: NOT RUN |
| B3 agentes e roupas por ofício | ADOPTED/PASS na função | fotos da GT-RESET-03 | acabamento feito na S05 |
| C matriz das 21 praças | ADOPTED/PASS | [Ilha Viva](../world/GT-RESET03-LIVING-ISLAND.md) | atividades novas: S04 |
| C1 rota secreta, telhados, guardião | ADOPTED/PASS | `LIVING`, `PARTY` 34/34, filme | diversão: humano |
| C2 Pulso Orbital | ADOPTED/PASS com 1 e 2 jogadores | `LIVING`, filme | 3 e 4: NOT RUN |
| C3 Exploration Index | ADOPTED/PASS | 35 registros, servidor anota | o que uma descoberta dá: criador |
| D otimização e formas de longe | ADOPTED/PASS neste computador | tabelas dos dois QA | celular: NOT RUN |
| D cena densa com evento, medida à parte | PASS na S04 | p95 de 18,2 ms com o Pulso ligado | celular: NOT RUN |
| Testes de regressão | ADOPTED/PASS | 446 de 447 na S06.1 | `Wards_Test`: preço, decisão do criador |
| Playtest humano | NOT RUN | — | [roteiro](GT-RESET-03-PLAYTEST.md) |

## Pendências abertas
| Nível | O quê | Quem |
|---|---|---|
| P0 | nenhuma conhecida | — |
| P1 antes de publicar | medir em celular de verdade | criadores, com o arquivo; eu leio os números |
| P1 antes de publicar | salvamento real e internet real | precisa de autorização |
| P2 | detalhe miúdo de rocha e folhagem contra as pranchas; ponte de baixo não aparece da chegada | criador |
| P2 | primeira passagem por um bairro: casas simples por 15 a 40 s, quadros mais lentos | executor |
| P2 | entregas curtas pagam demais (`Wards_Test`) | preço, criador |
| P1 do som | sons provisórios; oito candidatos originais prontos | criador ouve e autoriza o envio |
| P3 | nome da galeria | criador |
| P3 | câmera na copa de uma árvore; Arraia muito perto da câmera; `STONES` falhou em 1 de 6 rodadas | executor |
| P3 | engasgo de 1,5 a 2 s na entrada: é do Studio, aparece num lugar vazio | medir no jogo publicado, quando houver |

## Último handoff: S06.1, 01/01/2027
- **Pedido:** a ordem única “Capital Viva”, da A à D, sem parar entre as subetapas, e **parar no fim** para a avaliação.
- **Commit anterior:** `2ee9d37`, entrega da S06.
- **Commits:** A `12daa5b`, B `191da30`, C `748e877`, código final `414b42f`. O commit seguinte da mesma branch traz a build, os filmes, as fotos e estes documentos.
- **Build:** `build/GravityTown-GTM03S061-preview.zip`, SHA-256 `d297b8348984e2a6ee9e33dcd6ebe9e445bdadc47998836a99a43f8c903f7b17`; lugar `d4b2384cf9c9f5c4a0b047021e1f68b19e15b839ed9de176fef313c751162c0c`.
- **O que mudou:** alturas do contrato, sete SkyLines, pontes embaixo, três quedas, casas e marcos novos, vegetação, vento, Arraia Orbital, carga à deriva, Fast Mode. Nenhum preço, prêmio ou perfil salvo mudou.
- **Posições:** 21 de 21 praças na tolerância, 29 de 29 ruas, 17 bairros. [Tabela](qa/GT-M03-S061-QA.md#posições-contra-o-contrato).
- **Testes, no arquivo final:** unitários 446/447; `ENTRY` 5/5, `LINES` 21/21, `ALOFT` 36/36, `STONES` 20/20, `RETURN` 26/26, `LIVING` 31/31, `PARTY` 35/35, no Studio, com até 2 jogadores. 21 minutos de jogo sem erro e sem a memória crescer.
- **NOT RUN:** pessoa jogando, celular, controle, outro computador, internet e salvamento reais, grupo de 3 e 4, som por ouvido humano.
- **Desempenho:** em alta, p95 de 18,8 a 21,0 ms já aquecido, e até 36,6 ms na primeira passagem. A cena pesa mais que a da S06. [Tabela](qa/GT-M03-S061-QA.md#desempenho).
- **Problemas:** nenhum P0 ou P1 de jogo conhecido; som provisório; `LENS_CASE` paga demais por minuto.
- **Gate humano:** **WAITING-HUMAN.** Nada da Ilha 2 foi começado.

## Handoff anterior: S06, 01/01/2027
- **Pedido:** seguir até a S06 sem novo comando e **parar nela** para a aprovação.
- **Commit anterior:** `184454d`, entrega da S05.
- **Commit do código:** `3115aca`. O commit seguinte da mesma branch traz a build, o filme, as fotos e estes documentos.
- **Build:** `build/GravityTown-GTM03S06-preview.zip`, SHA-256 `ccce3a26c34935e1034e9b09147318fa23c96e3e264a7a766d74fd5d7948e40f`; lugar `44e229b0f212a34314645d188d11f088e5c9f0c6c743d3bc4f6ec7038368d93b`.
- **O que mudou:** encostas, gramados e galeria vestidos; câmera da luta ao lado; anéis do golpe; três defeitos corrigidos. Nenhuma rota, regra ou valor novo.
- **Testes, no arquivo final:** unitários 420/421; `ENTRY` 5/5, `LINES` 21/21, `STONES` 20/20, `RETURN` 26/26, `LIVING` 31/31, `PARTY` 35/35, no Studio, com até 2 jogadores.
- **NOT RUN:** pessoa jogando, celular, controle, outro computador, internet e salvamento reais, grupo de 3 e 4, som por ouvido humano.
- **Desempenho:** em alta, leste 19,4 ms e oeste 19,8 ms no p95; em baixa, 18,6 e 18,8. [Tabela](qa/GT-M03-S06-QA.md#desempenho).
- **Problemas:** nenhum P0 ou P1 de jogo; som provisório; cinco diferenças artísticas contra as pranchas. [Lista](qa/GT-M03-S06-QA.md#o-que-ainda-difere-das-pranchas).
- **Gate humano:** **WAITING-HUMAN.** Nada da Ilha 2 foi começado.

## Handoff anterior: S05, 01/01/2027
- **Pedido:** a mesma autorização da S02: seguir até a S06 sem novo comando.
- **Commit anterior:** `94a1d70`, entrega da S04.
- **Commit do código:** `b911b3a`. O commit seguinte da mesma branch traz a build, o filme, as fotos e estes documentos.
- **Build:** `build/GravityTown-GTM03S05-preview.zip`, SHA-256 `1dbfa72f11c6a333bcb863559e912724c5f388bfff1aee98df1b457d31d196a8`; lugar `d0a5458901f507a4052026b7d69bcc2f73b9c2d15f88eafb9502d76f2def6a88`.
- **O que mudou:** índice da prancha, página de prontidão, agente que ajoelha, cartão de descoberta, português e inglês, pier sem grama. Nenhum valor novo.
- **Testes, no arquivo final:** unitários 418/419; `LIVING` 31/31, `PARTY` 35/35, `RETURN` 26/26, `STONES` 20/20, `ENTRY` 5/5, `LINES` 21/21, no Studio, com até 2 jogadores.
- **NOT RUN:** pessoa jogando, celular, controle, outro computador, internet e salvamento reais, grupo de 3 e 4.
- **Desempenho:** leste 18,7 ms e oeste 18,6 ms no p95. [Tabela](qa/GT-M03-S05-QA.md#desempenho).
- **Problemas:** nenhum P0 ou P1 de jogo; som provisório.
- **Gate humano:** PENDING.
- **Próxima etapa:** S06, já autorizada.

## Handoff anterior: S04, 01/01/2027
- **Pedido:** a mesma autorização da S02: seguir até a S06 sem novo comando.
- **Commit anterior:** `d29d6d1`, entrega da S03.
- **Commits do código:** `6d8079e` e `1f02c3f`. O commit seguinte da mesma branch traz a build, o filme, as fotos e estes documentos.
- **Build:** `build/GravityTown-GTM03S04-preview.zip`, SHA-256 `ba67c3d428a2bb82485c581db938b8b1284a003bd11d510134857f190de68f16`; lugar `72a4f4e82b0d96a7498f87e5576adc823dc0c23a129a96428426b62d8fca43fb`.
- **O que mudou:** seis pedras de órbita, 21 placas, mastro, ilhota, teto da galeria, caminhos até duas estações. Nenhum crédito ou força novos.
- **Testes, no arquivo final:** unitários 411/412; `STONES` 20/20, `LIVING` 31/31, `PARTY` 35/35, `RETURN` 26/26, `ENTRY` 5/5, `LINES` sem falha, no Studio, com até 2 jogadores.
- **NOT RUN:** pessoa jogando, celular, controle, outro computador, internet e salvamento reais, Pulso de 3 e 4.
- **Desempenho:** leste 18,5 ms e oeste 18,7 ms no p95. [Tabela](qa/GT-M03-S04-QA.md#desempenho).
- **Problemas:** nenhum P0 ou P1 de jogo; som provisório; dois P2 de aparência no fim do pier.
- **Gate humano:** PENDING.
- **Próxima etapa:** S05, já autorizada.

## Handoff anterior: S03, 01/01/2027
- **Pedido:** a mesma autorização da S02: seguir até a S06 sem novo comando.
- **Commit anterior:** `25a964e`, entrega da S02.
- **Commit do código:** `293ea5b`. O commit seguinte da mesma branch traz a build, o filme, as fotos e estes documentos.
- **Build:** `build/GravityTown-GTM03S03-preview.zip`, SHA-256 `232a382a101a697c035059c42e5422fb2cd8e23392924089e1f032abe8c8000b`; lugar `a74aad502bd2968b2f6a5bc348e3269569933610abe33cf33d55b9ec6161d8ad`.
- **O que mudou:** Training Guardian novo, pista do salto, trava da mira, pulso e ajuda visíveis, torres de descanso. Vida, dano e prêmio iguais.
- **Testes:** unitários 408 de 409; `PARTY` 35/35, `LINES` 21/21, `LIVING` 31/31, `RETURN` 26/26, `ENTRY` 5/5, no Studio, com até 2 jogadores.
- **NOT RUN:** pessoa jogando, celular, controle, outro computador, internet e salvamento reais, grupo de 3 e 4.
- **Desempenho:** durante a luta, 18,1 ms no p95. [Tabela](qa/GT-M03-S03-QA.md#desempenho).
- **Problemas:** nenhum P0 ou P1 de jogo; som provisório; P3 da câmera na luta.
- **Gate humano:** PENDING.
- **Próxima etapa:** S04, já autorizada.

## Handoff anterior: S02, 01/01/2027
- **Pedido:** “quero que voce vá até o S06, sem pedir o meu comando para liberar as etapas”. Vale para S02, S03, S04, S05 e S06; na S06 o trabalho para.
- **Commit anterior:** `a21efee`, entrega da S01.
- **Commit do código:** `ea1070e`. O commit seguinte da mesma branch traz a build, o filme, as fotos e estes documentos.
- **Build:** `build/GravityTown-GTM03S02-preview.zip`, SHA-256 `81dc8c532f08261a352637348b1b9c23ea5bddfee1f23c9d852256628c683a01`; lugar `acfbbee072a7b9ff4a1960cfbcaae02ad3fb858ca5f720e985598c8c7d3e1174`.
- **O que mudou:** rota piloto de SkyLines, placas do desvio, cinco modelos, suíte `LINES`.
- **Testes:** unitários 407 de 408; `LINES` 21/21, `ENTRY` 5/5, `LIVING` 31/31, `PARTY` 34/34, `RETURN` 26/26, no Studio, com até 2 jogadores.
- **NOT RUN:** pessoa jogando, celular, controle, outro computador, internet e salvamento reais, 3 ou mais na linha.
- **Desempenho:** quadro típico igual ao da S01; picos maiores no oeste. [Tabela](qa/GT-M03-S02-QA.md#desempenho).
- **Problemas:** nenhum P0 ou P1 de jogo; som provisório; um P3, o cabo perto da câmera ao soltar.
- **Gate humano:** PENDING.
- **Próxima etapa:** S03, já autorizada.

## Handoff anterior: S01, 01/01/2027
- **Pedido:** “execute a proxima etapa”: a S01, e só ela.
- **Commit anterior:** `f783d8b`, entrega da S00.
- **Commit do código:** `7583b5c`. O commit seguinte da mesma branch traz a build, o filme, as fotos e estes documentos.
- **Build:** `build/GravityTown-GTM03S01-preview.zip`, SHA-256 `9bc928bfe2e65cc21ad58eba33ab294565424d8ef9ce4f8ee02f0794ddb32d5b`; lugar `2e2ef727809981dd517472c163e91f77a21b0de6dd77457028cb2b290c7759ac`.
- **O que mudou:** lição da primeira subida, estabilizador S0, torre do sino com dois toques, onda da virada, poses da prancha FEEL-01, câmera atrás de colunas, oito sons candidatos.
- **Adotado, sem refazer:** relógio, física, campo pessoal, mixer, contas, First Ascension e os sistemas da GT-RESET-03.
- **Testes:** unitários 395 de 396; `ENTRY` 5/5, `LIVING` 31/31, `PARTY` 34/34, `RETURN` 26/26, no Studio, com até 2 jogadores.
- **NOT RUN:** pessoa jogando, fone e ouvido humano, celular, controle, outro computador, internet e salvamento reais, grupo de 3 e 4. Como fazer: [QA](qa/GT-M03-S01-QA.md#como-testar-em-5-minutos).
- **Desempenho:** igual ao da S00: quadro típico de 16,6 a 16,7 ms, p95 de 18,8 a 19,2. [Tabela](qa/GT-M03-S01-QA.md#desempenho).
- **Evidência:** um filme contínuo de 54 s com o som real, [registro](PROGRESS_VIDEO_LOG.md), e as imagens de [qa/gtm03s01](qa/gtm03s01/).
- **Decisões que esperam o criador:** os sons, o peso de desligar o estabilizador e dois nomes. [Perguntas](OPEN_DESIGN_QUESTIONS.md). Nenhuma impede a S02.
- **Gate humano:** PENDING.
- **Próxima etapa:** S02. Ela não foi começada. Comando: `Execute a próxima etapa do MASTER HANDOFF 03`.

## Handoff anterior: S00, 31/12/2026
- **Pedido:** começar pela S00, sobre a última entrega real, sem reconstruir; criar este registro.
- **Commit anterior:** `a5447f7`. ZIP e lugar conferidos contra o manifesto; nada por gravar.
- **Commit do código:** `abfed41`. O commit seguinte da mesma branch traz a build, as fotos e estes documentos.
- **Build:** `build/GravityTown-GTM03S00-preview.zip`, SHA-256 `08911946b66fb53ec564912b5dd46cb0b794ea40020da1c35e9e429e56cb606b`; lugar `6840f6c817131d5a1b8a3cfb94756aed4dc828e458ffc75c032980b464f86a30`.
- **O que mudou:** só imagem. Nuvens sob o Instituto, lâmpadas e vitrais que brilham, luz mais quente, piso e flores da chegada, céu mais leve.
- **Adotado:** todos os sistemas da GT-RESET-03, pela tabela acima.
- **Testes:** unitários 385 de 386; `ENTRY` 5/5, `LIVING` 31/31, `PARTY` 34/34, `RETURN` 23/23, no Studio, com até 2 jogadores.
- **NOT RUN:** pessoa jogando, celular, controle, outro computador, internet e salvamento reais, grupo de 3 e 4, som por ouvido humano. Como fazer: [QA](qa/GT-M03-S00-QA.md#como-testar-em-5-minutos) e [playtest](GT-RESET-03-PLAYTEST.md).
- **Desempenho:** quadro típico igual, 16,6 ms, p95 de 18,6 a 19,4 ms contra 18,6 a 18,8; até 10 % mais triângulos; cerca de 100 MB a mais. [Tabela](qa/GT-M03-S00-QA.md#desempenho).
- **Evidência:** oito imagens em [qa/gtm03s00](qa/gtm03s00/), a primeira com prancha, antes e agora. Sem filme novo, porque nada do que se joga mudou.
- **Decisões que esperam o criador:** o portal do Instituto visto da chegada e as [perguntas em aberto](OPEN_DESIGN_QUESTIONS.md). Nenhuma impede a S01.
- **Gate humano:** PENDING.
- **Próxima etapa:** S01. Ela não foi começada.

## Histórico
| Data | Etapa | Resultado | Commit |
|---|---|---|---|
| 31/12/2026 | GT-RESET-03, base | candidata local entregue | `c004c42`, entrega `a5447f7` |
| 31/12/2026 | S00 | PASS técnico, arte à espera dos criadores | `abfed41` |
| 01/01/2027 | S01 | PASS técnico; som PARTIAL; arte e som à espera dos criadores | `7583b5c` |
| 01/01/2027 | S02 | PASS técnico; som PARTIAL; à espera dos criadores | `ea1070e` |
| 01/01/2027 | S03 | PASS técnico; som PARTIAL; à espera dos criadores | `293ea5b` |
| 01/01/2027 | S04 | PASS técnico; som PARTIAL; à espera dos criadores | `1f02c3f` |
| 01/01/2027 | S05 | PASS técnico; som PARTIAL; à espera dos criadores | `b911b3a` |
| 01/01/2027 | S06 | PASS técnico; som PARTIAL; gate da Ilha 1 à espera do criador | `3115aca` |
| 01/01/2027 | S06.1 | PASS técnico, da A à D; som PARTIAL; gate da Ilha 1 à espera do criador | `414b42f` |
