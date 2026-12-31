# GT-RESET-02 — QA da fidelidade visual e do céu

**Estado:** a ilha inteira foi refeita e testada no Studio, por roteiro. Nada foi publicado e nenhum gate externo está aprovado. **A fidelidade às pranchas é parcial**, e as diferenças estão escritas abaixo, prancha por prancha. Quem aprova a arte são os criadores: [playtest de 10 a 15 minutos](../GT-RESET-02-PLAYTEST.md).
**Arquivo final:** `build/GravityTown-GTRESET02-preview.zip`, com um único `.rbxlx` dentro. SHA-256 do lugar: `47df48cb820a6ddb57075c9cc542082f80c5566ae77c7d59f11f7ff00caedc34`; do ZIP: `a8eb2e89bf934ac10b8727cc73b6e5246a8d3de9f6a6733340a4a1c9d341e6d1`. Código: commit `e170759`.
**Referências:** as dez pranchas e os contratos da branch `feature/gt-visual-production-atlas` (commit `a513ed7`), abertos em tamanho cheio. A branch não foi mesclada, como o contrato pede.
**Base:** GT-RESET-01, commit `b7907a0`. O arquivo dela não mudou.
**Ambiente:** 31/12/2026, Windows 11, Roblox Studio, RTX 3060, 16 GB. Até dois jogadores, neste mesmo computador.

**Como ler.** PASS: conferido e sem diferença que mude a cena. PARTIAL: a composição está lá e falta o que a coluna diz. FAIL: rodou e falhou. NOT RUN: não rodou.

## As dez entregas
| # | Pedido | Onde está |
|---|---|---|
| 1 | Panorama da ilha inteira | [frente](gtreset02/01-panorama.jpg) · [sudeste](gtreset02/02-panorama-sudeste.jpg) · [flanco](gtreset02/03-flanco.jpg) · [de cima](gtreset02/02b-ilha-vista-de-cima.jpg) |
| 2 | Chegada do jogador | [chegada](gtreset02/04-chegada.jpg) |
| 3 | Instituto por fora e por dentro | [fachada](gtreset02/10-instituto-fachada.jpg) · [reverso](gtreset02/11-instituto-reverso.jpg) · [de cima](gtreset02/12-instituto-de-cima.jpg) · [câmara](gtreset02/16-instituto-hero.jpg) · [vazio](gtreset02/18-instituto-para-baixo.jpg) · [olhar para cima](gtreset02/19-instituto-olhar-para-cima.jpg) |
| 4 | Perspectivas iguais às das pranchas | seção seguinte, mais [corte](gtreset02/K1-instituto-corte.jpg) e [planta](gtreset02/K2-instituto-planta.jpg) |
| 5 | Ruas e bairros | [Grand Ascent](gtreset02/20-rua-grand-ascent.jpg) · [Roofline](gtreset02/21-bairro-roofline.jpg) · [Waterstair](gtreset02/22-bairro-waterstair-lago.jpg) · [Observatory Quay](gtreset02/23-bairro-observatory-quay.jpg) · [Glasshouse](gtreset02/24-bairro-glasshouse.jpg) · [Millrace](gtreset02/25-bairro-millrace.jpg) · [Tanner's Steps](gtreset02/26-bairro-tanners.jpg) · [White Palace](gtreset02/27-white-palace.jpg) · [Long Pier](gtreset02/28-long-pier.jpg) · [Archive Hill](gtreset02/29-bairro-archive-hill.jpg) |
| 6 | Céu em várias direções e gravidades | [para cima](gtreset02/30-ceu-para-cima.jpg) · [para baixo](gtreset02/31-ceu-para-baixo.jpg) · [invertido](gtreset02/32-gravidade-invertida.jpg) · [gravidade lateral](gtreset02/33-gravidade-lateral.jpg) · [queda](gtreset02/34-queda-pelo-vazio.jpg) · [subida sobre a baía](gtreset02/36-para-cima-sobre-a-baia.jpg) · [nos anéis](gtreset02/37-passagem-pelos-aneis.jpg) |
| 7 | Vídeo de exploração real | [2 min 22 s](../../progress-videos/2026-12-31_GT-RESET-02_e170759_v01_arrival-institute-trials-fall-turn.mp4) e [54 s](../../progress-videos/2026-12-31_GT-RESET-02_e170759_v02_west-crescent-palace-heart.mp4), cada um numa tomada só. [Registro](../PROGRESS_VIDEO_LOG.md) |
| 8 | Referência e jogo, lado a lado | [todas numa imagem](gtreset02/C00-TODAS.jpg) e a tabela abaixo |
| 9 | Desempenho e testes | este arquivo |
| 10 | Candidata local | o ZIP acima |

As fotos são do jogo, sem edição de cor. O corte, a planta do Instituto e as duas mesas de peças são do Blender, com os mesmos arquivos que o jogo carrega.

## Comparação com as pranchas
| Prancha | Lado a lado | Resultado | O que falta para a prancha | Motivo ou próximo passo |
|---|---|---|---|---|
| GT-01 MASTER, planta | [C11](gtreset02/C11-TOP-PLAN.jpg) | PASS no traçado | A embaixo, C atrás, B à direita, D à esquerda, E no alto e F no centro estão no lugar. As ruas são outras | os 17 bairros e seus contratos foram mantidos |
| GT-01 MASTER, vista | [C01](gtreset02/C01-MASTER.jpg) | PARTIAL | a prancha separa **três massas por vazio**; a nossa é um anel contínuo, aberto ao norte, com fendas na chegada. As casas parecem menores dentro da ilha | cortar o anel tiraria caminhos a pé entre bairros. Decisão de vocês |
| GT-02 ARRIVAL | [C02](gtreset02/C02-ARRIVAL.jpg) | PARTIAL | fonte à esquerda, Coração sobre a escadaria e Instituto à direita, como na prancha. **O Coração está mais longe e menor**, com a base atrás dos telhados. A prancha tem mais flores no primeiro plano | aproximar o Coração exige encurtar a Grand Ascent |
| GT-02 REVERSE | [C03](gtreset02/C03-REVERSE.jpg) | PARTIAL | do nosso porto celeste se vê o Instituto, o Coração e a cidade. **O navio é outro:** casco com balão, e na prancha é uma nave lisa. A plataforma é mais baixa que a da prancha | redesenhar o navio |
| GT-02 FLANK | [C04](gtreset02/C04-FLANK.jpg) | PARTIAL | massa, pontas de rocha, quedas e ilhas distantes estão lá. As quedas têm borda mais dura que a névoa pintada | mais névoa custa transparência, que pesa em celular |
| GT-02 LOWER FACE | [C05](gtreset02/C05-LOWER-FACE.jpg) | PARTIAL | a face de baixo, o Coração e as quedas estão lá. **Não existe a galeria de arcos construída sob a rocha**, nem treino ali | é área jogável nova; ficou fora por ser gameplay novo |
| GT-03 KIT | [casas](gtreset02/K3-kit-24-casas.jpg) · [rua e jardim](gtreset02/K4-kit-rua-e-jardim.jpg) | PARTIAL | 24 casas diferentes, arcos, bancas, vasos, árvores e lampiões. O mármore tem menos veios e desgaste | texturas maiores pesam na entrada |
| GT-04 LANDMARKS | [palácio](gtreset02/27-white-palace.jpg) · [porto](gtreset02/28-long-pier.jpg) · [mirante](gtreset02/05-mirante-do-coracao.jpg) | PARTIAL | os marcos existem e se chega a todos. O berço do Coração é desenho próprio | a prancha não mostra essa peça de perto |
| GT-05 LIFE-LAW | [nos anéis](gtreset02/37-passagem-pelos-aneis.jpg) | PARTIAL | moradores, aves e treino por gravidade. **Não há criatura voadora nova** | o pedido proibiu sistema novo |
| GI MASTER | [C06](gtreset02/C06-GI-MASTER.jpg) | PARTIAL | vazio, cinco anéis, pista de parede, dois decks, deck invertido, galerias e globo, na mesma disposição. **Uma escada em caracol só**, e a galeria do fundo não chega até a parede oeste. O arco de baixo é fechado ao lado do portal | o lado oeste ficou livre para a pista de parede |
| GI ENTRY | [C07](gtreset02/C07-GI-ENTRY.jpg) | PARTIAL | mesma cena. Na prancha, os pilares são mais finos e nascem das nuvens; aqui há beiradas de rocha e grama no fundo do vazio | o Instituto fica sobre a ilha, e a rocha sustenta os decks |
| GI LANDING | [C08](gtreset02/C08-GI-LANDING.jpg) | PARTIAL | mesma cena, mais clara e com menos reflexo no piso | o motor não reflete o piso como a pintura |
| GI WALL TRACK | [C09](gtreset02/C09-GI-WALL.jpg) | PARTIAL | a pista funciona, com gravidade lateral de verdade. A luz ciano é mais fraca que na prancha | a luz forte estourava a parede |
| GI UPPER GALLERY | [C10](gtreset02/C10-GI-GALLERY.jpg) | PARTIAL | mesma vista de cima. Menos plantas pendentes | folhas são a parte mais cara para desenhar |

**O teto do Instituto.** A câmara não tem parede fechada: é um anel de arcos altos. Em cima há uma cúpula de nervuras com vidro. De dentro se vê o céu por ela; de fora ela é verde-água, como nas pranchas da cidade.

**O céu.** Pintado por nós no Blender, nas seis direções: azul profundo, nuvens grandes no horizonte, mar de nuvens embaixo e gelo fino em cima. Por cima dele há 42 nuvens com volume e as seis ilhas das próximas regiões, cada uma com a sua forma. Diferenças: há mais azul-escuro embaixo que na prancha, as nuvens com volume ficam finas vistas muito de baixo, e o céu não muda de hora.

## Testes
| Teste | Versão | Resultado |
|---|---|---|
| Entrada no jogo, 1 jogador (`ENTRY`) | arquivo final | PASS, 5 de 5. Nenhum toque perdido em 54 |
| Equipe, 2 jogadores (`PARTY`) | arquivo final | PASS, 34 de 34 |
| Salvar e voltar, 2 jogadores (`RETURN`) | arquivo final | PASS, 23 de 23, na memória do Studio |
| Registro do jogo durante 4 minutos | arquivo final | PASS, nenhum erro |
| Unitários | final, com a porta de testes | **369 de 370**, com 34 SKIPPED |
| Câmera: 8.736 olhares em 52 lugares | final, com a porta de testes | 10 encostam em pedra, nenhum na câmara do Instituto |
| Flight Trial · Trial of Vectors | final, com o roteiro do filme | PASS. Ouro em 7,4 s · ouro em 31,8 s |
| Física e relógio, 2 jogadores (`GT001`) | antes do novo ponto de chegada | PASS, 47 de 47 |
| Gancho nas 21 praças, 6.048 miras | idem | PASS. Todas têm alvo; 1 pouso recusado, no lago |
| Primeira Ascensão inteira | idem | PASS, os sete passos. A subida e os três anéis foram repetidos na versão nova: PASS |
| Cair fora da ilha, 8 lugares, e pelo vazio do Instituto | idem | PASS. De volta em 3,5 a 9 s, sempre num lugar aberto |
| Chão das ruas e plano dos 17 bairros | final | PASS |
| Textos (`check-strings`) | final | PASS, 2.811 |

**A falha é a mesma da GT-RESET-01:** `Wards_Test`, "nenhum bairro paga muito mais por minuto". As entregas curtas pagam demais. Preço é [decisão de vocês](../OPEN_DESIGN_QUESTIONS.md), e o teste não foi afrouxado. Os SKIPPED dependem de Downtown, The Divide ou do quarteirão antigo.

## Desempenho
Corpo e câmera correndo juntos a 36 studs/s, tela de 1914 × 764, sem outra carga na placa. Medido antes do novo ponto de chegada e do ajuste da câmera, que não acrescentam nada ao desenho.

| | GT-RESET-01, alta | **Agora, alta** | **Agora, baixa** |
|---|---:|---:|---:|
| Quadro típico (p50) | 16,5 ms | **16,6 ms** | **16,7 ms** |
| p95 | 20,9 ms | **19,6 ms** | **19,6 ms** |
| p99 | 38,8 ms¹ | **22,2 ms** | **21,0 ms** |
| Pior quadro | 94,4 ms¹ | **51,6 ms** | **38,2 ms** |
| Chamadas de desenho, típico | 398 | **394** | **311** |
| Chamadas de desenho, máximo | 958 | **767** | **620** |
| Triângulos, típico | 406 mil | **596 mil** | **525 mil** |
| Triângulos, máximo | 807 mil | **1.152 mil** | **954 mil** |
| Memória | 3.555 a 3.650 MB | **3.472 MB** | — |

¹ A placa dividia o tempo com uma renderização do Blender. Essas duas linhas não se comparam.

Dentro do Instituto: p95 de 19,5 ms na alta e 19,1 ms na baixa.

**As chamadas de desenho** pararam de crescer: o pico caiu 20 %, porque o que está longe virou uma peça por bairro, com a mesma silhueta. **O preço foi em triângulos: 47 % a mais** no caso típico.

### Entrada e engasgos
| | GT-RESET-01 | **Agora** |
|---|---:|---:|
| Primeiro passo | 4,9 s | **3,9 a 6,3 s**, em quatro medidas; 5,2 s no arquivo final |
| Praça desenhada | 5,1 s | **3,1 a 5,5 s** |
| Pior engasgo enquanto carrega | 2,07 s | **0,76 a 0,79 s**, antes de o jogador ter controle |
| Pior engasgo depois | 0,65 s | **0,16 a 0,21 s** |
| Resposta aos comandos, no meio e no pior caso | 48 · 110 ms | **33 · 161 ms** |
| Tamanho do lugar | 61,2 MB | **82,5 MB** |
| Arte guardada no lugar | — | 48,0 MB, de um teto de 55 |

**De onde vinha o engasgo:** o céu e a arte da praça eram montados de uma vez. Agora entram em fatias: primeiro um céu pequeno, depois a praça, depois o Coração, e as faces grandes do céu por último, aos 8 a 10 s. Numa das medidas, com a janela do Studio atrás de outra, houve um quadro de 3,46 s; não se repetiu com a janela na frente.

**Não medi de novo** quanto a entrada baixa pela rede. O lugar é 35 % maior, então deve ser mais que os 35,9 MB da GT-RESET-01.

**Gráficos baixos:** [a ilha no mínimo](gtreset02/40-panorama-graficos-minimos.jpg). Marcos, casas distantes e Coração continuam lá, com a mesma forma.

## Defeitos achados e corrigidos
| ID | O que era |
|---|---|
| GT-RESET2-F1 | no Instituto, ao olhar para cima, a câmera atravessava o piso e a tela ficava bege. Achado ao rever o filme |
| GT-RESET2-F2 | na chegada, a fonte escondia o Coração. O ponto de entrada mudou, e a primeira aula leva até a Grand Ascent |
| GT-RESET2-F3 | quem era recuperado na Roofline voltava com uma árvore na frente da câmera |
| GT-RESET2-F4 | algumas colunas dos decks do Instituto terminavam no ar; ganharam rocha embaixo |
| GT-RESET2-F5 | os engasgos da entrada, acima |

## O que não foi testado
- Ninguém jogou ainda. Se a ilha é bonita, se a escala impressiona e se as provas ficaram divertidas na câmara nova: NOT RUN.
- Celular de verdade, controle, outro computador, internet de verdade.
- Equipe com 3 ou 4 pessoas conectadas.
- Salvamento real do Roblox.
- O som, por ouvido humano. Nenhum som mudou.

## Limites que ficam
| Limite | Nível |
|---|---|
| Triângulos 47 % maiores: celular fraco | P1 antes de publicar |
| Quatro marcos passam do limite de triângulos que fixei para eles; o maior é o White Palace, com 23,3 mil | P2 |
| Câmera ainda passa por trás de colunas e copas; em dois mirantes pode encostar na pedra | P3 |
| Escadas de algumas casas, pilares estreitos e a haste do porto têm colisão simplificada | P3 |
| Casas simples demais quando vistas no limite da troca para a forma distante | P3 |
| A praça do palácio pertence ao bairro Waterstair, e a tela diz "Waterstair" ali | pergunta de nome |

## Voltar atrás
A GT-RESET-01 está intacta em `build/GravityTown-GTRESET01-preview.zip`. `main` não foi tocada.
