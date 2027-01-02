# Creature Forge: registro de qualidade

Data: 01/01/2027. Branch `feature/gt-creature-forge-modeling`, a partir de `2ee9d37`.

**O que existe:** 18 criaturas modeladas, com rig, kit dormente, três níveis de detalhe e clipes, rodando em um laboratório isolado do Roblox Studio. São os 6 colossos e os 12 mini-bosses das regiões 01 a 06.

**O que não existe:** nenhuma delas é um boss pronto. Não há vida, dano, IA, recompensa, arena nem lugar definitivo no mapa. Downtown (B08/M08) ficou como conceito e Meridian não foi iniciada.

Vocabulário: `PASS` foi testado e passou; `PARTIAL` passou em parte; `NOT RUN` não foi testado.

| Onde está | O quê |
|---|---|
| [MODEL-MANIFEST.json](MODEL-MANIFEST.json) | Medidas, arquivos com hash, rig, sockets, proxies, clipes, envelopes e situação de cada criatura |
| [SITE-MANIFEST.json](SITE-MANIFEST.json) | O que cada site de encontro precisa guardar: volumes, aproximação, ponto de vista, gatilhos, saída e LOD |
| [renders/](renders/) | Quatro vistas de cada criatura com o avatar. [Os seis colossos](renders/COLECAO-COLOSSOS.jpg) e [os doze mini-bosses](renders/COLECAO-MINI-BOSSES.jpg), cada folha em uma só escala |
| [videos/](videos/) | Um vídeo contínuo por região e os dois vídeos de destaque, gravados dentro do Studio |
| [evidence/](evidence/) | Saída bruta dos testes e das filmagens |
| [README da forja](../../tools/blender/creature_forge/README.md) | Comandos para refazer tudo |

## Como foi testado

Tudo rodou em `CreatureForgeLab.rbxlx`, no Studio deste PC, com um jogador.

| Prova | Resultado |
|---|---|
| Regras do encontro, sem mundo (`EncounterSpec`) | 13 de 13 PASS |
| Fora do alcance, a criatura continua dormindo | 18 de 18 |
| Entrar no alcance com linha de visão inicia o despertar | 18 de 18, entre 0,65 e 0,93 s |
| Encostar e pular nela por 3,2 s não a provoca; o jogador segue com 100 de vida | 18 de 18 |
| Ataque com índice `DESCONHECIDO` ou `AINDA NÃO` é recusado e ela segue neutra | 18 de 18 |
| Ataque com índice `PREPARADO` leva só ao rótulo ACTIVE DEMO, e ela volta ao repouso | 18 de 18 |
| Titã: o olhar escondido espera até o jogador cruzar o segundo limite | PASS |
| Quem chega no meio da cena vê a mesma pose | 18 de 18, desvio de 0,0000 stud (simulado com um segundo modelo, não com um segundo cliente) |
| Caminhada de longe para perto e de volta: nunca dois LODs juntos, nunca nenhum | 18 de 18 |
| Campos UP, LATERAL, RADIAL e FLOW giram só a criatura | PASS com a Fera de Âncora; `Workspace.Gravity` ficou em 196,2 |
| Pulso do Beemote leva ao mirante só quem pediu | PASS: pouso em pé, 100 de vida, nada preso no personagem |

<!-- TABELAS: geradas por run.py manifest -->

### Situação por criatura

| ID | Criatura | Modelo | Rig | Kit dormente | Despertar | Repouso | Passiva até o ataque | LOD no lab | Entrada tardia | FULL | FAST | 2 jogadores | Celular |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `GT_B01_ORBITAL_COLOSSUS` | Colosso Orbital | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | NOT RUN | NOT RUN |
| `GT_M01_ORBITAL_RAY` | Arraia Orbital | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | NOT RUN | NOT RUN |
| `GT_M01_ANCHOR_GARGOYLE` | Fera de Âncora | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | NOT RUN | NOT RUN |
| `GT_B02_ROOT_TITAN` | Titã das Raízes | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | NOT RUN | NOT RUN |
| `GT_M02_ROOT_BOAR` | Javali de Raiz | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | NOT RUN | NOT RUN |
| `GT_M02_HOLLOW_LYNX` | Lince do Tronco | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | NOT RUN | NOT RUN |
| `GT_B03_REEF_LEVIATHAN` | Leviatã do Recife | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | NOT RUN | NOT RUN |
| `GT_M03_REEF_MANTA` | Raia do Recife | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | NOT RUN | NOT RUN |
| `GT_M03_SHELL_CRAB` | Caranguejo-Concha | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | NOT RUN | NOT RUN |
| `GT_B04_DUNE_BASTION` | Bastião das Dunas | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | NOT RUN | NOT RUN |
| `GT_M04_DUNE_SCARAB` | Escaravelho da Duna | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | NOT RUN | NOT RUN |
| `GT_M04_SOLAR_LIZARD` | Lagarto de Vidro Solar | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | NOT RUN | NOT RUN |
| `GT_B05_STORM_RAKER` | Rasgador da Tempestade | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | NOT RUN | NOT RUN |
| `GT_M05_RIFT_HAWK` | Gavião da Fenda | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | NOT RUN | NOT RUN |
| `GT_M05_CRAG_CRAWLER` | Rastejante de Basalto | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | NOT RUN | NOT RUN |
| `GT_B06_GLACIAL_BEHEMOTH` | Beemote Glacial | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | NOT RUN | NOT RUN |
| `GT_M06_PRISM_WOLF` | Lobo Prismático | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | NOT RUN | NOT RUN |
| `GT_M06_FROST_BORER` | Escavador da Geada | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | PASS | NOT RUN | NOT RUN |

### Tamanho medido

H = 5 studs (avatar do laboratório). Ordem: altura × envergadura × profundidade.

| Criatura | Meta do dossiê (H) | Medido (H) | Medido (studs) | Desvio | Motivo, quando passa de 10 % |
|---|---|---|---|---|---|
| Colosso Orbital | 24,0 × 17,0 × 12,0 | 23,8 × 18,0 × 9,6 | 119 × 90 × 48 | -1 % / +6 % / -20 % | O corpo é um arco: um torso mais fundo escondia o anel e o núcleo de quem olha do chão. Pés e manoplas dão a profundidade. |
| Arraia Orbital | 2,0 × 7,0 × 4,0 | 1,2 × 6,9 × 4,3 | 6 × 35 × 22 | -40 % / -1 % / +8 % | Medida planando de asas niveladas; o voo com batida de asa varre 7,7 H de altura. |
| Fera de Âncora | 1,8 × 1,6 × 3,0 | 1,9 × 1,4 × 3,4 | 9 × 7 × 17 | +3 % / -13 % / +12 % | Postura estreita de felino; a cauda em gancho alonga a medida. |
| Titã das Raízes | 34,0 × 22,0 × 18,0 | 35,4 × 26,5 × 15,1 | 177 × 132 × 76 | +4 % / +20 % / -16 % | Braços abertos e copa larga; o tronco é mais raso para caber escondido atrás da árvore observada. |
| Javali de Raiz | 2,2 × 1,7 × 3,5 | 2,3 × 1,7 × 3,6 | 11 × 9 × 18 | +3 % / +2 % / +2 % |  |
| Lince do Tronco | 1,5 × 1,0 × 3,2 | 1,7 × 0,8 × 3,0 | 9 × 4 × 15 | +15 % / -25 % / -7 % | Os galhos da cabeça contam na altura; o corpo é estreito como o de um felino. |
| Leviatã do Recife | 23,0 × 25,0 × 46,0 | 21,7 × 26,8 × 49,8 | 109 × 134 × 249 | -5 % / +7 % / +8 % |  |
| Raia do Recife | 1,4 × 5,0 × 3,5 | 1,4 × 5,0 × 4,3 | 7 × 25 × 22 | +3 % / -1 % / +23 % | A cauda conta na profundidade. |
| Caranguejo-Concha | 1,6 × 2,8 × 2,4 | 1,8 × 2,7 × 2,4 | 9 × 14 × 12 | +11 % / -4 % / +1 % | O jardim de coral sobre a concha conta na altura. |
| Bastião das Dunas | 24,0 × 25,0 × 38,0 | 24,6 × 27,5 × 35,8 | 123 × 138 × 179 | +3 % / +10 % / -6 % |  |
| Escaravelho da Duna | 1,6 × 2,0 × 3,0 | 1,6 × 2,0 × 3,1 | 8 × 10 × 16 | -1 % / +0 % / +4 % |  |
| Lagarto de Vidro Solar | 1,3 × 1,0 × 4,0 | 1,2 × 1,1 × 3,9 | 6 × 6 × 19 | -5 % / +10 % / -3 % |  |
| Rasgador da Tempestade | 22,0 × 50,0 × 34,0 | 22,7 × 50,8 × 35,4 | 114 × 254 × 177 | +3 % / +2 % / +4 % |  |
| Gavião da Fenda | 1,5 × 5,0 × 3,0 | 1,6 × 5,2 × 3,0 | 8 × 26 × 15 | +7 % / +4 % / -1 % |  |
| Rastejante de Basalto | 1,6 × 1,7 × 3,0 | 1,6 × 1,8 × 2,9 | 8 × 9 × 15 | -2 % / +7 % / -3 % |  |
| Beemote Glacial | 29,0 × 19,0 × 40,0 | 28,9 × 20,9 × 43,8 | 144 × 105 × 219 | +0 % / +10 % / +9 % |  |
| Lobo Prismático | 1,7 × 1,0 × 3,5 | 1,9 × 1,0 × 3,5 | 9 × 5 × 17 | +9 % / -2 % / -1 % |  |
| Escavador da Geada | 1,6 × 1,8 × 2,8 | 1,6 × 1,9 × 3,0 | 8 × 9 × 15 | +0 % / +4 % / +5 % |  |

### Geometria, rig e materiais

| Criatura | LOD0 | LOD1 | LOD2 | Peças do kit dormente (LOD0) | Partes | Ossos | Materiais | Proxies | Sockets | Pacote (LOD0 + 1 + 2) |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Colosso Orbital | 59.441 | 25.435 | 9.544 | 9.966 | 125 | 46 | 6 | 20 | 13 | 1.728 KB |
| Arraia Orbital | 6.300 | 2.606 | 1.240 | 804 | 27 | 17 | 5 | 4 | 7 | 141 KB |
| Fera de Âncora | 14.598 | 5.430 | 1.926 | 132 | 57 | 26 | 4 | 12 | 10 | 331 KB |
| Titã das Raízes | 68.495 | 23.140 | 7.114 | 26.644 | 82 | 32 | 7 | 13 | 14 | 2.645 KB |
| Javali de Raiz | 14.544 | 5.718 | 1.967 | 8.720 | 52 | 28 | 5 | 7 | 10 | 722 KB |
| Lince do Tronco | 14.654 | 5.756 | 1.880 | 11.785 | 46 | 25 | 5 | 7 | 9 | 802 KB |
| Leviatã do Recife | 68.170 | 29.038 | 9.578 | 19.770 | 131 | 70 | 9 | 12 | 16 | 2.602 KB |
| Raia do Recife | 12.566 | 5.070 | 1.662 | 5.712 | 22 | 15 | 8 | 4 | 6 | 400 KB |
| Caranguejo-Concha | 14.660 | 5.590 | 1.846 | 3.956 | 66 | 24 | 6 | 7 | 5 | 468 KB |
| Bastião das Dunas | 38.304 | 14.872 | 4.730 | 11.600 | 123 | 38 | 7 | 18 | 18 | 1.217 KB |
| Escaravelho da Duna | 11.392 | 4.840 | 1.806 | 2.842 | 74 | 29 | 7 | 8 | 5 | 360 KB |
| Lagarto de Vidro Solar | 14.528 | 5.602 | 1.896 | 3.996 | 93 | 30 | 7 | 7 | 5 | 505 KB |
| Rasgador da Tempestade | 47.888 | 19.200 | 9.574 | 6.904 | 226 | 68 | 7 | 17 | 26 | 1.359 KB |
| Gavião da Fenda | 8.916 | 5.120 | 2.044 | 1.048 | 76 | 28 | 6 | 7 | 10 | 325 KB |
| Rastejante de Basalto | 11.324 | 3.608 | 1.676 | 1.078 | 75 | 26 | 5 | 10 | 15 | 315 KB |
| Beemote Glacial | 42.654 | 14.510 | 5.678 | 15.466 | 146 | 55 | 8 | 19 | 18 | 1.344 KB |
| Lobo Prismático | 12.134 | 5.790 | 1.958 | 5.930 | 76 | 41 | 7 | 8 | 12 | 523 KB |
| Escavador da Geada | 9.896 | 3.852 | 1.742 | 4.504 | 62 | 32 | 7 | 9 | 8 | 398 KB |

### Clipes (segundos)

| Criatura | Dormant | Reveal | ReadyIdle | LookAt | Locomotion | TelegraphPreview | ActionPreview | Recovery | Reset | Outros |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| Colosso Orbital | 8,0 | 13,0 | 12,0 | 6,0 | 4,4 | 2,4 | 1,5 | 2,6 | 7,0 | Stagger 2,4, CoreOpen 1,6, CoreClose 1,6 |
| Arraia Orbital | 8,0 | 4,8 | 6,0 | 5,0 | 1,8 | 1,4 | 1,4 | 1,4 | 3,4 | Stagger 1,5, CoreOpen 1,7, CoreClose 1,5 |
| Fera de Âncora | 6,0 | 4,6 | 6,0 | 5,0 | 0,9 | 1,4 | 0,8 | 1,1 | 3,2 | Stagger 1,5 |
| Titã das Raízes | 8,0 | 16,0 | 8,0 | 7,0 | 3,6 | 2,3 | 1,2 | 2,2 | 7,0 | Watching 6,0, Stagger 2,2, CoreOpen 2,1, CoreClose 1,9 |
| Javali de Raiz | 6,0 | 4,8 | 6,0 | 5,0 | 0,8 | 1,6 | 1,0 | 1,7 | 3,4 | Stagger 1,5 |
| Lince do Tronco | 6,0 | 4,6 | 6,0 | 5,0 | 1,0 | 1,4 | 1,0 | 1,6 | 3,2 | Stagger 1,5 |
| Leviatã do Recife | 8,0 | 13,0 | 8,0 | 8,0 | 4,4 | 2,1 | 1,1 | 2,4 | 7,0 | Stagger 2,2, CoreOpen 2,0, CoreClose 1,8 |
| Raia do Recife | 6,0 | 4,9 | 6,0 | 5,0 | 1,9 | 1,4 | 1,3 | 1,4 | 3,4 | Stagger 1,5, CoreOpen 1,7, CoreClose 1,5 |
| Caranguejo-Concha | 6,0 | 4,6 | 6,0 | 5,0 | 0,7 | 1,4 | 0,8 | 1,2 | 3,2 | Stagger 1,5, CoreOpen 1,4, CoreClose 1,2 |
| Bastião das Dunas | 8,0 | 13,0 | 8,0 | 8,0 | 3,2 | 2,2 | 1,1 | 2,3 | 7,0 | Stagger 2,2, CoreOpen 2,1, CoreClose 1,9 |
| Escaravelho da Duna | 6,0 | 4,6 | 6,0 | 5,0 | 0,8 | 1,4 | 0,8 | 1,5 | 3,4 | Stagger 1,5, CoreOpen 1,6, CoreClose 1,5 |
| Lagarto de Vidro Solar | 6,0 | 4,8 | 6,0 | 5,0 | 0,6 | 1,2 | 0,8 | 1,2 | 3,6 | Stagger 1,2, CoreOpen 1,3, CoreClose 1,1 |
| Rasgador da Tempestade | 8,0 | 13,0 | 8,0 | 8,0 | 3,6 | 2,0 | 1,1 | 2,2 | 7,5 | Stagger 2,1, CoreOpen 1,9, CoreClose 1,7 |
| Gavião da Fenda | 6,0 | 5,0 | 6,0 | 5,0 | 2,8 | 1,2 | 0,8 | 1,0 | 3,6 | Stagger 1,3, CoreOpen 1,4, CoreClose 1,2 |
| Rastejante de Basalto | 6,0 | 4,9 | 6,0 | 5,0 | 1,5 | 1,3 | 0,9 | 1,4 | 4,0 | Stagger 1,3, CoreOpen 1,4, CoreClose 1,2 |
| Beemote Glacial | 8,0 | 13,0 | 8,0 | 7,0 | 4,2 | 2,3 | 1,1 | 2,4 | 7,5 | Stagger 2,2, CoreOpen 2,0, CoreClose 1,8 |
| Lobo Prismático | 6,0 | 4,6 | 6,0 | 5,0 | 0,7 | 1,2 | 1,0 | 1,5 | 3,2 | Stagger 1,5 |
| Escavador da Geada | 6,0 | 4,8 | 6,0 | 5,0 | 1,1 | 1,4 | 0,9 | 1,5 | 3,4 | Stagger 1,5 |

### Espaço que o mapa futuro precisa guardar

| Site proposto | Criatura | Raio de descoberta | Envelope do despertar (studs) | Folga entre o envelope e quem está no raio | Largura livre sugerida | Altura livre sugerida |
|---|---|---:|---|---:|---|---:|
| `GT_CF_B01_RUIN_TWIN_TOWERS` | Colosso Orbital | 95 | 203 × 145 × 104 | 23 | 144–198 | 152 |
| `GT_CF_M01_RAY_ORRERY` | Arraia Orbital | 30 | 67 × 34 × 60 | 6 | 55–76 | 33 |
| `GT_CF_M01_ANCHOR_PLINTH` | Fera de Âncora | 28 | 11 × 13 × 25 | 20 | 27–37 | 15 |
| `GT_CF_B02_WATCHING_GROVE` | Titã das Raízes | 140 | 252 × 230 × 300 | -35 | 212–291 | 240 |
| `GT_CF_M02_BREATHING_MOUND` | Javali de Raiz | 28 | 26 × 20 × 33 | 12 | 29–39 | 15 |
| `GT_CF_M02_HOLLOW_TRUNK` | Lince do Tronco | 30 | 25 × 28 × 31 | 19 | 24–33 | 31 |
| `GT_CF_B03_BREATHING_REEF` | Leviatã do Recife | 130 | 310 × 447 × 321 | -18 | 398–547 | 384 |
| `GT_CF_M03_CORAL_LEAF` | Raia do Recife | 30 | 29 × 36 × 29 | 17 | 40–55 | 34 |
| `GT_CF_M03_TURNING_SHELL` | Caranguejo-Concha | 26 | 18 × 13 × 18 | 17 | 22–30 | 13 |
| `GT_CF_B04_UNFOLDING_CANYON` | Bastião das Dunas | 110 | 386 × 192 × 288 | 7 | 287–394 | 197 |
| `GT_CF_M04_SAND_CIRCLE` | Escaravelho da Duna | 26 | 17 × 14 × 21 | 14 | 25–34 | 13 |
| `GT_CF_M04_GLASS_VEIN` | Lagarto de Vidro Solar | 28 | 25 × 23 × 24 | 19 | 31–43 | 18 |
| `GT_CF_B05_FOUR_FINS_PERCH` | Rasgador da Tempestade | 150 | 360 × 283 × 263 | 3 | 406–559 | 294 |
| `GT_CF_M05_WINGED_STONE` | Gavião da Fenda | 30 | 43 × 30 × 45 | 9 | 41–57 | 34 |
| `GT_CF_M05_LILAC_RIDGE` | Rastejante de Basalto | 26 | 22 × 10 × 21 | 15 | 23–32 | 11 |
| `GT_CF_B06_SLEEPING_GLACIER` | Beemote Glacial | 180 | 382 × 198 × 543 | -92 | 350–482 | 198 |
| `GT_CF_M06_PRISM_DRIFT` | Lobo Prismático | 30 | 22 × 12 × 43 | 5 | 28–38 | 12 |
| `GT_CF_M06_FROST_HEAVE` | Escavador da Geada | 26 | 23 × 16 × 25 | 15 | 24–32 | 12 |

Folga negativa: o envelope passa do raio. No Titã e no Beemote é o chão parado do kit, onde se anda. No Leviatã são nadadeiras a 37 studs de altura ou mais e uma prateleira do recife ao lado.

<!-- FIM DAS TABELAS -->

## Filmagens

Tudo foi gravado no laboratório, com a câmera de filmagem do próprio lugar. Na montagem só juntei os trechos, reduzi o tamanho, tirei a trilha vazia e pus o nome da criatura no canto.

| Vídeo | Conteúdo |
|---|---|
| [Região 01](videos/regiao-01-gravity-town.mp4) | Colosso, Arraia e Fera: despertar FULL, movimentos do Colosso, despertar FAST |
| [Região 02](videos/regiao-02-verdant-crown.mp4) | Titã, Javali e Lince |
| [Região 03](videos/regiao-03-azure-sanctum.mp4) | Leviatã, Raia e Caranguejo |
| [Região 04](videos/regiao-04-sunfall.mp4) | Bastião, Escaravelho e Lagarto |
| [Região 05](videos/regiao-05-tempest-veil.mp4) | Rasgador, Gavião e Rastejante |
| [Região 06](videos/regiao-06-frostveil.mp4) | Beemote, Lobo e Escavador, mais o pulso com o salto opcional ligado |
| [Destaque: as torres do Colosso](videos/destaque-torres-do-colosso.mp4) | As duas torres que se levantam |
| [Destaque: o olhar escondido do Titã](videos/destaque-olhar-escondido-do-tita.mp4) | A espreita atrás da árvore e a revelação |

São 43 gravações medidas em [films.txt](evidence/films.txt): 44.786 quadros, 19 deles acima de 34 ms. Em 35 gravações não houve nenhum quadro lento. O pior foi de 187 ms, na Arraia FULL. Cada filme carrega só uma criatura de perto, neste PC; isso não prevê o desempenho no mapa nem em celular.

## Não testado

- **Dois jogadores reais.** O PC tem 15,8 GB e dividia a memória com os Studios da outra sessão. Dois clientes e um servidor não caberiam sem atrapalhar. A entrada tardia foi medida por simulação, o que não substitui este teste.
- **Celular, tablet, toque e controle.** Nenhum foi testado.
- **Lugar publicado.** Nada foi enviado ao Roblox.
- **Câmera relativa à gravidade** (documento 07). Os campos locais giram a criatura; a câmera do laboratório continua a padrão.

## Limites e pendências, em ordem de prioridade

1. **Tempo de montagem no laboratório.** Como nada foi publicado, o Studio monta as malhas durante o jogo: 2,4 a 6,7 s até a primeira versão aparecer e 5,5 a 9,9 s até a versão de perto. Com as malhas publicadas esse custo sai, mas publicar depende da sua aprovação.
2. **Teste com dois clientes e em celular**, antes de pôr qualquer uma no mapa.
3. **Muitas partes por colosso** (82 a 226). É o preço do rig de peças rígidas; vale medir de novo no mapa, com a cidade em volta.
4. **Três LODs fora da faixa por até 3,3 %:** LOD1 do Beemote (14.510) e do Bastião (14.872), abaixo dos 15 mil, e LOD2 do Gavião (2.044), acima dos 2 mil. A silhueta se manteve, então não mexi nas malhas.
5. **Som.** Os pontos de áudio estão marcados no rig, mas não há som: exigiria arquivo enviado ao Roblox.
6. **Arraia Orbital.** A branch da Ilha 1 já tem a sua. Esta fica guardada como complemento, sem substituir nada, até decisão sua.
7. **GLB.** É gerado por comando quando preciso e não é guardado no repositório. Exportei o Colosso (LOD1, 46 ossos, 12 clipes) e o Lobo (LOD0, 41 ossos, 10 clipes). Não abri os arquivos em outro programa. Os materiais chegam simples, só com cor de vértice.
