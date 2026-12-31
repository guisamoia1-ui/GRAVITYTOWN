# Gravity Town em anel: planta técnica e montagem (GT-RESET-02)

> **A GT-RESET-03 mudou parte desta planta:** três massas em vez de um anel, Coração mais alto e maior, luz, anéis do Instituto só em treino e uma galeria sob a praça. A lista está em [Ilha Viva](GT-RESET03-LIVING-ISLAND.md). Esta página fica como registro da GT-RESET-02.

O que está construído no arquivo entregue. Provas, comparação com as pranchas e o que falta: [QA](../development/qa/GT-RESET-02-QA.md). A [planta anterior](GT-RESET01-GRAVITY-TOWN-COVERAGE.md), em meia-lua, continua valendo só para a GT-RESET-01.

![A ilha de cima, ao lado da prancha](../development/qa/gtreset02/C11-TOP-PLAN.jpg)

**H = 5 studs**, a altura de um avatar. É a régua desta página. Os números impressos nas pranchas não foram usados como medida, como o contrato manda.

**Eixos:** x para leste, z para o sul, y para cima. Quem chega olha para o norte. O centro do anel é o Coração, em (0, 235, −630). A planta inteira nasce de um arquivo, `src/gt002/art/isle.json`; [desenho gerado dele](../development/qa/gtreset02/00-planta-tecnica.jpg).

## As seis áreas
| Área | O que é | Onde (x, y, z) | Tamanho | Liga com |
|---|---|---|---|---|
| **A** Chegada | praça da fonte orbital, plana, com arcada em volta | 0, 120, 0 | 30 H de largura | C pela Grand Ascent; bairros baixos pelas duas Bay Walks |
| **C** Avenida e mercado | Grand Ascent, com água no meio e lojas, até a praça alta | 0, 150, −296 | rua de 9 H, praça de 26 H | A, D e B |
| **B** Instituto | câmara aberta sobre um vazio | 440, 204, −560 | vazio de 50 × 39 H, 34 H da entrada até o óculo | C pela East Avenue; E pela Star Road |
| **D** Jardins | encosta oeste: estufa, prado, lago, Roofline e palácio | de −238, 170 a −252, 308 | 28 H de subida | C pela West Avenue; laços por Kite, Lake e Ridge |
| **E** Porto celeste | píer, hangar, farol, dois decks e o portal | 286, 262, −990 | decks de até 12 H | B pela Star Road e Harbor Road |
| **F** Coração | núcleo, três anéis inclinados e feixe, no vazio | 0, 235, −630 | anel maior com cerca de 45 H | só se vê; mirantes na praça C, no lago, no palácio e no porto |

Do ponto mais baixo ao mais alto das praças são 188 studs, 38 H. A chegada fica embaixo e o palácio no alto, em lados opostos. A superfície vista de cima tem cerca de 0,9 milhão de studs², com um raio a cada 8 studs; as ilhotas entram na conta.

**Rota principal, a pé:** A → C → B → E. **Descobertas:** o lago e o palácio, no oeste; o mirante do cabo (CROSSING), no norte. **O porto não tem viagem.** O portal é um marco, e nada promete partida.

## Praças
| Praça | Bairro (ID) | Centro (x, y, z) | Raio |
|---|---|---|---:|
| ARRIVAL | `CLOCKGATE` | 0, 120, 0 | 74 |
| ORBIT | `WHITE_STAIRS` | 0, 150, −296 | 64 |
| ARCH | `ARCHIVE_HILL` | −238, 170, −304 | 34 |
| INST | `GRAVITY_INSTITUTE` | 440, 190, −357 | 46 |
| RUIN | `GRAVITY_INSTITUTE` | 592, 188, −330 | 34 |
| ARENA | `GRAVITY_INSTITUTE` | 446, 224, −742 | 30 |
| BOND | `BONDED_STORES` | 248, 166, −292 | 34 |
| TRAM | `TRAMSHED` | 240, 146, −122 | 32 |
| RIGGERS | `RIGGERS_REST` | 404, 170, −206 | 26 |
| MILL | `MILLRACE` | −222, 142, −128 | 26 |
| TANNER | `TANNERS_STEPS` | −392, 182, −190 | 26 |
| GLASS | `GLASSHOUSE_TERRACES` | −540, 206, −330 | 31 |
| MEADOW | `APOTHECARY_WALK` | −404, 198, −452 | 26 |
| KITE | `KITE_GREEN` | −604, 228, −510 | 27 |
| LAKE | `WATERSTAIR` | −394, 226, −610 | 25 |
| CHIMNEY | `CHIMNEY_ROW` | −548, 262, −716 | 26 |
| ROOFLINE | `ROOFLINE` | −372, 276, −812 | 35 |
| PALACE | `WATERSTAIR` | −252, 308, −930 | 28 |
| OBS | `OBSERVATORY_QUAY` | 396, 240, −872 | 31 |
| PIER | `LONG_PIER` | 286, 262, −990 | 34 |
| CROSSING | `OBSERVATORY_QUAY` | 92, 284, −1030 | 31 |

São 29 ruas, de 19 a 46 studs de largura. Todas começam e terminam numa praça. Há 45 pontos de volta depois de uma queda, 41 balcões e 2.563 superfícies para o gancho. Os 17 bairros e os nomes internos são os mesmos, então contas e contratos continuam a achar o lugar.

## O Instituto
![Corte](../development/qa/gtreset02/K1-instituto-corte.jpg)

As medidas são a partir do meio da câmara, no nível da entrada (y = 204).

| Letra na prancha | O que é | Onde | Uso |
|---|---|---|---|
| A | entrada e balcão | 0, 0, 74, raio 27 | chegada, púlpito das provas, área neutra |
| A | plataforma de lançamento | −72, 0, 60, raio 12 | começa a Flight Trial |
| B | pista de parede, com setas | parede oeste | gravidade para o lado |
| F | cinco anéis suspensos | de (−50, 16, 42) a (52, 50, −24) | rota da Flight Trial |
| E | deck de chegada, sobre uma coluna em leque | 84, 26, −12, raio 31 | fim do voo e começo da prova de vetores |
| D | deck invertido | 80, 102, −6, raio 30 | o chão dele é a face de baixo, com a gravidade para cima |
| C | galeria de observação, ao norte, e a meia-lua acima dela | alturas 44 e 74 | observação, e as puxadas da prova do gancho |
| — | globo com hélice de luz | 0, 112, −8 | marco |

**Quem cai** no vazio volta ao deck E em cerca de 9 s, sem perder nada. **A gravidade não foi duplicada:** as duas provas usam o mesmo campo pessoal da GT-RESET-01, e quem está só passeando na câmara não sente a prova do outro.

## Como as peças são feitas
Tudo é modelado por scripts do Blender, em `tools/blender`, sem asset de fora, sem upload e sem ID. O gerador do projeto lê os modelos e põe malha, forma distante, colisão e material no lugar.

| Família | Peças | Colisão |
|---|---|---|
| Casas | 24 modelos, em cinco famílias, com loja, varanda, cúpula, torre ou jardim no telhado | caixas simples |
| Marcos | Instituto, Coração, palácio, estufa, observatório, estação, hangar, farol, torre do sino, rotunda, cúpula, moinhos, decks, portal, navios | caixas simples; o Coração não tem |
| Rocha | 6 penhascos, 3 pontas, 11 ilhotas de 3 modelos | o chão tem a sua; as pontas não |
| Água | 4 quedas, rios, lago, fontes | não |
| Verde | 9 árvores, canteiros, sebes, trepadeiras | só o tronco |
| Rua | arcada, arcos, bancas, lampiões, bandeiras, vasos, mesas, estátua | caixas simples |

São 126 modelos de perto e 80 formas distantes. [Mesa das casas](../development/qa/gtreset02/K3-kit-24-casas.jpg) · [mesa da rua e do jardim](../development/qa/gtreset02/K4-kit-rua-e-jardim.jpg) · [regras de modelagem](../tools/blender/README.md).

## Luz e céu
| | Valor |
|---|---|
| Estilo | Realistic, com sombras globais |
| Sol | 14h09, latitude 62: vem baixo o bastante para dar sombra nos arcos |
| Brilho | 2,6; exposição 0 |
| Ambiente | (0,65 · 0,565 · 0,545); fora (0,58 · 0,53 · 0,555): sombra rosada, nunca preta |
| Atmosfera | densidade 0,16, sem névoa |
| Bloom | 0,25, só acima de 1,6 |
| Cor | contraste 0,12, saturação 0,06 |

O céu são seis faces pintadas no Blender e guardadas no próprio lugar. Entram em fatias: uma versão pequena primeiro, depois as quatro direções, depois baixo e cima. Com o céu próprio, o reflexo do bronze e do vidro mostra as nossas nuvens.
