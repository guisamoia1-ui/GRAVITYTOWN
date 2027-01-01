# GT-M03-S00 — Diagnóstico e acabamento da Ilha 1

**Estado:** candidata local, testada no Studio por roteiro. Nada foi publicado. **Ninguém jogou nem julgou a arte ainda.**
**Arquivo:** `build/GravityTown-GTM03S00-preview.zip`, com um `.rbxlx` dentro. SHA-256 do lugar: `6840f6c817131d5a1b8a3cfb94756aed4dc828e458ffc75c032980b464f86a30`; do ZIP: `08911946b66fb53ec564912b5dd46cb0b794ea40020da1c35e9e429e56cb606b`. Código: commit `abfed41`.
**Base:** GT-RESET-03, commit `a5447f7`. Conferida antes de começar: nada por gravar, hashes iguais aos do manifesto. O arquivo dela não mudou.
**Referências abertas:** plano mestre 03 no commit `24af414`, prancha mestra do Instituto, as cinco pranchas da Ilha 1 e GT-P03-ART-01.
**Ambiente:** 31/12/2026, Windows 11, Roblox Studio, RTX 3060, 16 GB, tela 1914 × 764.

PASS: rodou e fez o esperado. PARTIAL: existe, e falta o que a linha diz. NOT RUN: não rodou.

## O que mudou
![Prancha, antes e agora](gtm03s00/00-prancha-antes-agora.jpg)

| Diferença da prancha | O que foi feito | Resultado |
|---|---|---|
| O fundo do Instituto era rocha, grama e sombra; na prancha são nuvens | mar de nuvens modelado, com aberturas para o céu de baixo | PASS: [da grade](gtm03s00/04-instituto-da-grade.jpg) · [da sacada](gtm03s00/05-instituto-da-sacada.jpg). Ainda aparecem pontas de rocha em três arcos do fundo |
| Lâmpadas, vitrais e setas pareciam apagados em toda a ilha | o motor não deixava brilhar peças com textura; agora brilham | PASS: [entrada do Instituto](gtm03s00/03-instituto-entrada.jpg) |
| Sombra azul-escura, pedra fria | luz ambiente mais clara e quente, pedra mais polida | PASS no que foi pedido; o gosto é de vocês |
| Piso da chegada com lâminas soltas e poucas flores na arcada | piso em anéis de pedra e bronze, glicínias, estandartes, bancas e mesas | PASS: [primeira vista](gtm03s00/01-primeira-vista.jpg) |
| Céu de um azul só, escuro | azul mais leve e horizonte mais claro | PASS: [para cima](gtm03s00/06-ceu.jpg) |

Outras fotos: [panorama](gtm03s00/02-panorama.jpg) · [de lado, com a face de baixo](gtm03s00/07-flanco.jpg). As fotos são do jogo, sem edição de cor; a folha só recorta e põe lado a lado. As fotos 06 e 07 são de uma versão do mesmo dia, antes do último ajuste das nuvens do Instituto.

**Não mudou:** física, relógio, contas, preços, textos, colisões, planta, 17 bairros e 21 praças. As nuvens são só imagem: quem cai continua caindo e voltando.

## O que ainda difere das pranchas
| Diferença | Nível | Onde tratar |
|---|---|---|
| Visto da chegada, o Instituto é um tambor com cúpula; a prancha mostra um portal alto de frente para a praça | P2 | decisão de vocês: muda o marco |
| As encostas do oeste têm casas menores e menos jardins suspensos que a pintura | P2 | S04 |
| Gramados largos e lisos na massa do leste | P2 | S04 |
| Bonded Stores, Tramshed e Riggers' Rest sem atividade própria | P2 | S04 |
| Pontas de rocha em três arcos baixos do Instituto | P3 | S05 |
| Câmera atrás de colunas; a galeria se chama "White Stairs" na tela | P3 | S01 e nome de vocês |

## Mapa A–F, ida e volta
Caminhos calculados pelo próprio Roblox sobre as colisões do arquivo final, a pé, sem dash nem gancho. Nenhum trecho tem degrau que barre o passo.

| Trecho | Ida | Volta |
|---|---:|---:|
| A Chegada → C Avenida e praça alta | 365 studs | existe |
| C → B Instituto | 543 | 544 |
| B → E Porto celeste | 900 | 1.022 |
| C → D Jardins do oeste | 510 | existe |
| D → White Palace | 656 | existe |
| E → mirante do cabo | 220 | 220 |
| F Coração | só se vê | — |

## Testes
| Teste | Resultado |
|---|---|
| Unitários, doze grupos | **385 de 386**, 34 SKIPPED. Um dos grupos, `GTU02A`, rodou na montagem anterior; depois dela só a forma das nuvens mudou |
| Entrada, 1 jogador (`ENTRY`) | PASS, 5 de 5; 50 toques de 50 chegaram |
| Ilha viva, 2 jogadores (`LIVING`) | PASS, 31 de 31 |
| Equipe e guardião, 2 jogadores (`PARTY`) | PASS, 34 de 34 |
| Salvar e voltar, 2 jogadores (`RETURN`) | PASS, 23 de 23, na memória do Studio. Inclui cair da ilha e voltar |
| Plantas dos 17 bairros (`check-wards`) | PASS, nenhum problema |
| Caminhos dos 17 bairros (`check-walks`) | PASS |
| Textos (`check-strings`) | PASS, 2.929 textos |

**A falha que fica** é a conhecida: `Wards_Test`, entregas curtas pagam demais. É preço, decisão de vocês, e o teste não foi afrouxado.
**Uma falha causada por esta etapa e corrigida:** as nuvens fizeram o bairro do Instituto passar 2,5 % do peso que um bairro pode ter. O limite não mudou. As nuvens ficaram com 12 mil triângulos em vez de 19 mil, sem as faces que ninguém vê.
**Uma ferramenta corrigida:** `check-walks` parava com erro desde a GT-RESET-01, por procurar o quarteirão antigo.

## Desempenho
Mesmo dia, mesma máquina, mesma corrida de 60 studs por segundo. Uma volta varia da outra, então a tabela mostra a faixa das rodadas.

| | GT-RESET-03 | **Agora** |
|---|---:|---:|
| Leste, alta: p50 · p95 do quadro | 16,7 · 18,6 a 18,8 ms | **16,6 · 18,6 a 19,4 ms** |
| Leste, alta: p99 · pior | 22,2 a 23,7 · 37 a 49 ms | **20,7 a 26,4 · 36 a 122 ms** |
| Leste, alta: chamadas de desenho, típico · pico | 370 · 793 | **342 a 392 · 764 a 1.130** |
| Leste, alta: triângulos, típico · pico | 480 · 927 mil | **430 a 501 · 816 a 1.433 mil** |
| Oeste, alta: p95 · p99 | 18,9 · 23,6 ms | **18,9 a 19,8 · 23,2 a 28,1 ms** |
| Oeste, alta: triângulos, típico · pico | 310 · 868 mil | **286 a 312 · 895 a 998 mil** |
| Leste, baixa: p95 · p99 | 18,5 · 25,1 ms | **18,7 · 22,9 ms** |
| Entrada do Instituto, parado: triângulos · chamadas | 622 mil · 394 | **686 mil · 417** |
| Memória, na mesma rodada | 5,64 a 5,75 GB | **70 a 110 MB a mais** |

Rodadas: duas da versão anterior, três da nova, a última no arquivo final. Oeste: uma e duas. Baixa: uma de cada, na versão de trabalho.
**Leitura:** o quadro típico é o mesmo. A cena ficou até 10 % mais pesada. O pico de 1.433 mil apareceu em uma rodada de três; no arquivo final, no mesmo lugar, foram 816 mil.
**Memória** é do Studio inteiro, não de um celular.

**Entrada:** primeiro passo em 4,1 s, praça desenhada em 4,0 s, céu inteiro em 8,4 s.

## O engasgo de 2 segundos da entrada
| O que foi aberto no Studio | Pior quadro |
|---|---:|
| o jogo inteiro | 1,60 s |
| o jogo sem o nosso código de cliente | 1,64 s |
| um lugar vazio, só com um piso | 1,45 e 1,68 s |

**O engasgo é do cliente de teste do Studio, e não do jogo.** Os nossos, enquanto a cidade chega, ficam em 0,20 a 0,25 s. No jogo publicado: NOT RUN. Deixa de ser P1 do código e vira uma medida a fazer quando vocês autorizarem um teste privado.

## O que não foi testado
- Nenhuma pessoa jogou: beleza, conforto da luz e diversão são de vocês.
- Celular, controle, outro computador, internet de verdade, salvamento real.
- Grupo de 3 e 4 pessoas; cena cheia com evento, medida à parte.
- Som, por ouvido humano.
- Filme novo: não foi feito. Nada do que se joga mudou; o da GT-RESET-03 continua valendo para os sistemas.

## Como testar em 5 minutos
1. Extraia o ZIP, abra o `.rbxlx` no Studio e aperte **Play**.
2. Na chegada, pare por 5 segundos. **O piso, as flores e a luz agradam?**
3. Siga a First Ascension até o Instituto e olhe por cima da grade. **Parece um salão no céu?**
4. Em Settings, ponha a qualidade baixa. **A ilha continua a mesma?**

O roteiro completo é o [playtest da GT-RESET-03](../GT-RESET-03-PLAYTEST.md), com este arquivo.

## Arquivos tocados
`assets/gravity-town/models` (2 modelos novos: nuvens e arco com estandarte) · `assets/gravity-town/sky` · `assets/uptown/materials/IvorySlabs` · `src/gt002/art/catalog.json` · `tools/blender` · `tools/art` · `tools/build-town.ps1`, `tools/check-walks.ps1` · `town.project.json` (luz).
