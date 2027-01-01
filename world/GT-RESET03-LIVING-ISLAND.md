# Gravity Town, Ilha Viva (GT-RESET-03)

> O que cada lugar da ilha 1 oferece, o que é verdadeiro no jogo de hoje e o que ainda é ideia. Os números vêm do código (`ExplorationRules`, `PulseRules`, `SessionPlan`, `CreatureRules`, `isle.json`). Quando o código mudar, este texto muda junto. A planta e a escala continuam em [GT-RESET02-GRAVITY-TOWN-RING.md](GT-RESET02-GRAVITY-TOWN-RING.md).

## A forma
A ilha continua do mesmo tamanho e agora se lê como **três massas**: a da **Chegada** (Praça da Estação, parque, frente), a do **Instituto** (leste e porto) e a do **Oeste** (arquivo, estufas, lago, Roofline, White Palace). Entre elas há vazios de verdade, com mar de nuvens embaixo, e poucas ligações largas:

| Ligação | De → para | Como se passa |
|---|---|---|
| Grand Ascent | Chegada → Orbit Square | a pé, larga, de frente para o Coração |
| Arco da baía leste | Chegada → Tramshed | a pé, sobre o vazio |
| Arco da baía oeste | Chegada → Millrace | a pé, sobre o vazio |
| Star Road | Orbit Square → Instituto | a pé, em arcada |
| West Rim | Orbit Square → oeste | a pé, em arcada |

Quem cai volta sozinho ao último ponto seguro em cerca de 4 a 5 segundos.

**O que mudou na planta técnica da GT-RESET-02** (o resto daquela página continua valendo):

| | GT-RESET-02 | Agora |
|---|---|---|
| Massas | um anel contínuo, aberto ao norte | três, com vazio entre elas |
| Centro do Coração | 0, 235, −630 | 0, 288, −630, e 42 % maior; o maior aro tem uns 375 studs |
| Luz ambiente | (0,65 · 0,565 · 0,545), rosada | (0,46 · 0,44 · 0,49); fora (0,47 · 0,47 · 0,57), azulada |
| Luz ambiente, na S00 do plano mestre | — | (0,53 · 0,48 · 0,465), quente; fora (0,575 · 0,525 · 0,525); brilho 2,2 |
| Brilho · contraste · saturação | 2,6 · 0,12 · 0,06 | 2,25 · 0,15 · 0,10 |
| Anéis do Instituto | fixos na câmara | só aparecem para quem prepara o Flight |
| Sob a praça alta | rocha | galeria, com duas escadas |

## As 21 praças
**Função:** S social, T passagem, D descoberta, P prova, C combate, R descanso. **Recompensa:** "registro" é a linha no Exploration Index; ela não dá força nem créditos.

| Praça | Função | O que já se faz ali | O que chama de longe | Chegar | Recompensa verdadeira | Se cair ou errar | O que falta |
|---|---|---|---|---|---|---|---|
| Station Square (ARRIVAL) | S T | chegada, First Ascension, central de entregas, mercado | a fonte e o Coração | é onde se nasce | First Ascension, registro | CP_GROUND, CP_ASCENT | mural de eventos |
| Orbit Square (ORBIT) | S D | bússola, cartório, chancelaria, casa das cartas, torre | portões de estrela nas duas escadas que descem | a pé | registro; **mapa antigo** na galeria de baixo | CP_WHITE_STAIRS, CP_GALLERY_EAST e WEST | nada para esta fase |
| Institute Court (INST) | S P | agentes, balcão das provas, câmara | a fachada e as bandeiras | a pé | medalhas, estabilizador de órbita | CP_INSTITUTE | sons próprios |
| Cliff Ruin (RUIN) | C D | Driftlings | energia ciano entre as pedras | a pé | créditos do encontro, Force, registro | CP_CLIFF | um segredo próprio |
| Guardian Terrace (ARENA) | C | Training Guardian, só ou em grupo | o disco de duelo | a pé, por trás do Instituto | créditos, vitória, registro | CP_ARENA | segundo guardião (só com aprovação) |
| Archive Hill (ARCH) | R D | pátio de leitura, arquivo, contador de histórias, **pedra de órbita no mirante** | a esfera armilar | a pé | registro | CP_ARCHIVE | pequena investigação |
| Glasshouse Terraces (GLASS) | R | estufa e casa das sementes | vidro e verde | a pé | registro | CP_GLASSHOUSE | prova de estabilização |
| Apothecary Meadow (MEADOW) | S R | boticário, destilaria, fonte | flores roxas | a pé | registro | CP_APOTHECARY | nada para esta fase |
| Lake Terrace (LAKE) | R C | guarda da comporta, Driftlings perto | a água | a pé | registro, créditos do encontro | CP_WATERSTAIR | nada para esta fase |
| Kite Green (KITE) | R C | casa das pipas, moinho, Driftlings, **pedra na ilhota a oeste** | as pipas | a pé | registro, créditos do encontro | CP_KITE_GREEN | circuito de vento |
| Chimney Row (CHIMNEY) | S | padaria e ferraria | fumaça e chaminés | a pé | registro | CP_CHIMNEY_ROW | nada para esta fase |
| Roofline (ROOFLINE) | P D | **corrida pelos telhados**, sótão das redes | disco dourado no passadiço do telhado | a pé; a corrida pede o gancho | registro da corrida e da praça | CP_RIDGE_STREET | recorde de tempo |
| White Palace (PALACE) | D R | jardim e guardião da casa, vista | a cúpula mais alta do oeste | a pé, no fim da rampa | registro | CP_CREST | salão com história |
| North Crossing (CROSSING) | T R | mirante | a ponte e as ilhas ao fundo | a pé | registro | CP_CROSSING | nada para esta fase |
| Long Pier (PIER) | S T | capitania, refeitório, navio parado, **mirante com lunetas, pedra e portão fechado** | o navio celeste | a pé | registro | CP_LONG_PIER | viagem (fechada de propósito) |
| Observatory Quay (OBS) | S D | escritório, observatório com telescópio, **Pulso Orbital** ao lado | feixe no céu quando o evento chega | a pé | registro do evento | CP_STAR_LANDING | nada para esta fase |
| Bonded Stores (BOND) | T | casa de contagem | galpões | a pé | registro | CP_BOND_STREET | atividade própria |
| Tramshed (TRAM) | T P | cabine de sinais, triagem, **pedra no telhado da estação** | trilhos e sinais | a pé | registro | CP_TRAMSHED | atividade própria |
| Riggers' Rest (RIGGERS) | R P | sótão de cordas, **mastro que se sobe, com uma pedra no alto** | o mastro | a pé | registro | CP_RIGGERS_REST | atividade própria |
| Millrace (MILL) | R T | moinho, carpinteiro de rodas | a roda d'água | a pé | registro | CP_MILL_QUAY | nada para esta fase |
| Tanner's Steps (TANNER) | S T | curtume e sapateiro | as escadas | a pé | registro | CP_TANYARD | nada para esta fase |

**Leitura honesta (S04):** onze praças têm uma atividade própria: as seis de antes (ORBIT, INST, RUIN, ARENA, ROOFLINE, OBS) e cinco que ganharam uma pedra de órbita (ARCH, TRAM, RIGGERS, KITE, PIER). Todas têm uma placa com os nomes das vizinhas. As outras vivem de gente, balcão, vista e caminho. **Bonded Stores é a mais fraca**: tem a SkyLine e um balcão.

## O que é novo e inteiro
1. **Galeria inferior.** Das duas pontas da Orbit Square descem escadas para um passeio por baixo da praça, preso à rocha por arcos. O chão tem duas falhas, de uns 18 studs, que pedem salto e dash; quem cai volta ao alto da escada. No meio há um mapa antigo do céu. Volta pela outra escada. **Desde a S04, quem está lá quando a cidade vira fica de pé no teto**, anda e lê uma pedra; quando a gravidade desce, volta ao chão.
2. **Corrida dos telhados.** Começa num disco dourado acima da Roofline. Cinco marcas em até 90 segundos: três ganchos, um salto com dash por cima da rua, um último gancho até o mirante. De lá se desce para a mesma praça.
3. **Encontros que já existiam.** Driftling e Training Guardian. O painel diz READY, CHALLENGING ou TRAIN FIRST antes de ir. A fórmula é a mesma.
4. **Pulso Orbital.** Evento público ao lado do Observatório.

| Pulso Orbital | Valor |
|---|---|
| Primeiro, depois que o servidor abre | 80 s |
| Espera entre dois | 240 s |
| Aviso, com feixe no céu e no mapa | 20 s |
| Tempo para firmar as três âncoras | 92 s |
| A gravidade do anel troca | a cada 8 s |
| Firmar uma âncora | 6 s para uma pessoa. Com mais gente o esforço total cresce: duas juntas levam 4,5 s, quatro levam 3,75 s |
| Quantas pessoas | 1 a 4 |
| Falhar | não custa nada |

## Câmara do Instituto
A sala fica **vazia** quando ninguém treina. Desde a S00, o fundo é um mar de nuvens, só imagem: quem cai atravessa e volta. O que aparece é só da pessoa que pediu; quem está ao lado continua vendo a sala livre. Nada disso tem colisão nem sombra, e o servidor não desenha nada.

| Prova | O que aparece | Estado |
|---|---|---|
| Flight Trial | cinco anéis, uma passagem de cada vez | pronta |
| Trial of Vectors | setas nas paredes e discos nos pisos | pronta |
| Hook Trial | três placas e o disco de chegada | pronta, nova |
| Resistência (ficar firme em trocas seguidas) | — | PROPOSED |
| Precisão (pousos cada vez menores) | — | PROPOSED |
| Força (alvos que devolvem o golpe) | — | PROPOSED |
| Domínio combinado (voo, vetor e gancho juntos) | — | PROPOSED |

As propostas não têm número, prêmio nem código.

## Quem é quem
- **Agentes do Instituto:** casaco azul-petróleo de gola alta com friso dourado. Vesper recebe no balcão; há cadetes e colegas pela casa.
- **Gente da cidade:** a roupa segue o ofício do lugar: jardins, mercado, porto, telhados, oficinas.
- Só quem pode ajudar mostra a tecla. A saudação é uma frase.

## Interiores escolhidos
Já se entra em balcões com mobília própria. Três servem de destino: **arquivo** (estantes e mesas), **oficinas** (bigorna, cadinho e forno em Chimney Row) e **observatório** (planetário e telescópio). Os 41 balcões continuam. Nenhuma sala vazia foi aberta só para contar.

## Exploration Index
É uma aba do mesmo painel do Gravity Index: 21 praças, 2 segredos, 6 pedras, 3 provas, 3 encontros. Total: 35. O servidor anota quando vê o avatar no lugar.

| Recompensa | Verdade hoje? |
|---|---|
| Créditos do Driftling e do Guardião | sim, os mesmos de antes, com recibo |
| Medalhas das provas e estabilizador de órbita | sim, os mesmos de antes |
| Linha no Exploration Index | sim |
| Título em texto (Wayfarer, Pulse Keeper, Finder of Hidden Things, Reader of Orbits, Cartographer of Gravity Town, One with the Island) | sim, só no painel |
| Força ou GI por andar | **não, de propósito** |
| Créditos por descoberta ou pelo Pulso | não; espera decisão dos criadores |
| Roupa, emote ou efeito | não; só ideia |

Os registros ficam no perfil que já existe (`ex1.<lugar>` e `ev1.pulse`). Dados reais do Roblox não foram usados.
