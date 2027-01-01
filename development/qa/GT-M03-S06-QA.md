# GT-M03-S06 — revisão final da Ilha 1

**Estado:** candidata local, testada no Studio por roteiro. Nada foi publicado. **Ninguém jogou ainda.**
**Gate da Ilha 1: WAITING-HUMAN.** Só o criador aprova. A Ilha 2 continua trancada.
**Arquivo:** `build/GravityTown-GTM03S06-preview.zip`, com um `.rbxlx` dentro. SHA-256 do lugar: `44e229b0f212a34314645d188d11f088e5c9f0c6c743d3bc4f6ec7038368d93b`; do ZIP: `ccce3a26c34935e1034e9b09147318fa23c96e3e264a7a766d74fd5d7948e40f`. Código: commit `3115aca`.
**Base:** S05, commit `184454d`. O arquivo dela não mudou.
**Referências abertas:** GT-01 MASTER e VIEWS, GT-P03-ART-01 (horizonte e qualidade baixa) e GT-P03-BOSS-01 (guardião).
**Ambiente:** 01/01/2027, Windows 11, Roblox Studio, RTX 3060, 16 GB.

PASS: rodou e fez o esperado. PARTIAL: existe, e falta o que a linha diz. NOT RUN: não rodou.

## O que mudou
| O quê | Antes | Agora | Resultado |
|---|---|---|---|
| Encostas e gramados | só ciprestes, grama lisa | bosques misturados, canteiros, 16 recantos com luz | PASS |
| Galeria inferior | pedra nua | trepadeiras, lilases, flores e lanternas | PASS |
| Câmera na luta | o corpo do jogador cobria o guardião | ela fica um pouco ao lado | PASS |
| Golpe no guardião | sem o rastro da prancha | anéis saem da mão, como no quadro 4 | PASS |
| Cabo ao soltar da SkyLine | cruzava a tela de perto | fica 90 % transparente junto da câmera | PASS |

![Antes, à esquerda, e agora](gtm03s06/03-antes-e-depois.jpg)

Nas três primeiras linhas a câmera é a mesma. Na última, a foto de agora foi tirada mais de perto.
Mais fotos: [galeria de cabeça para baixo](gtm03s06/04-galeria-de-cabeca-para-baixo.jpg) · [guardião, prancha e jogo](gtm03s06/06-guardiao-prancha-e-jogo.jpg) · [pátio do Instituto](gtm03s06/08-patio-do-instituto.jpg).

## Defeitos achados e corrigidos
- **Buraco no canto da grande escada do Instituto.** Quem caísse ali ficava preso embaixo do pátio. O chão foi fechado, e a ilha inteira foi varrida: 8.751 pontos, nenhuma outra armadilha encontrada.
- **Uma placa dentro do ringue** tapava o guardião. Foi para a borda.

## Lista do gate
| | Item | Estado | Prova |
|---|---|---|---|
| 1 | Primeira queda sem ajuda, estabilizador, segunda subida | PASS | filme, `RETURN` |
| 1 | Ligar e desligar o estabilizador; Orbit Mk1 preservado | PASS | `RETURN` |
| 1 | Controles respondem | PASS no Studio | `ENTRY`: 53 de 53 toques |
| 1 | Movimento reduzido, mudo e volume | PASS | luta com movimento reduzido e corpo R6; mudo zera o medidor, volume cai de 80 a 40 % |
| 1 | Som junto com a ação | PARTIAL | está no filme; nenhum ouvido humano conferiu |
| 2 | Relógio de 60 s, campos locais, morrer e voltar | PASS | filme, `LIVING`, `RETURN` |
| 2 | Dash, gancho, SkyLine pela estação e pelo gancho, soltar | PASS | `LINES`, filme |
| 2 | Dois jogadores sem interferência | PASS | cinco suítes com 2 |
| 2 | Atalhos indevidos: sem licença, de longe, pelo cliente | PASS, recusados | `LINES`, `STONES`, `RETURN` |
| 2 | Celular | PARTIAL | [emulador de iPhone 14](gtm03s06/07-celular-emulado.jpg), não aparelho |
| 3 | Câmara vazia e com treino, agentes, índice, perfil antigo | PASS | `LIVING`, `PARTY`, `RETURN`, na memória do Studio |
| 4 | Explorar a pé e no ar, rota de baixo, pedras, guardião, Pulso | PASS com 1 e 2 | `STONES`, `LIVING`, `PARTY`, filme |
| 4 | Grupo de 3 e 4 | NOT RUN | pesado demais para este computador |
| 5 | Horizonte e aparência em alta e baixa | PASS | [comparação](gtm03s06/02-qualidade-alta-e-baixa.jpg) |
| 5 | Revisão humana da arte | **WAITING-HUMAN** | — |
| 6 | Sons originais | **EXCEÇÃO a confirmar** | provisórios; oito candidatos prontos desde a S01, à espera de escuta e autorização de envio |

## Testes
| Teste | Resultado |
|---|---|
| Unitários, doze grupos | **420 de 421** |
| `ENTRY`, 1 jogador | PASS, 5 de 5; primeiro passo em 5,5 s |
| `LINES`, 2 jogadores | PASS, 21 de 21 |
| `STONES`, 2 jogadores | PASS, 20 de 20, duas vezes |
| `RETURN`, 2 jogadores | PASS, 26 de 26 |
| `LIVING`, 2 jogadores | PASS, 31 de 31 |
| `PARTY`, 2 jogadores | PASS, 35 de 35 |

Tudo nesta tabela rodou **no arquivo final**. A falha que fica é a conhecida: `Wards_Test`, entregas curtas pagam demais. É preço, decisão de vocês.

**Uma falha que não se repetiu:** o grupo `GTU07` rodou 15 vezes. Em uma delas, um dos seus 17 testes falhou, e o nome dele não ficou registrado. As outras 14 passaram inteiras. Causa não encontrada: P3.

## Desempenho
Mesma máquina, corrida de 60 studs por segundo, na montagem com a ponte de teste. Alta: segunda passagem. Baixa: uma passagem.

| | S05, alta | **S06, alta** | **S06, baixa** |
|---|---:|---:|---:|
| Leste: p50 · p95 · p99 | 16,6 · 18,7 · 22,3 ms | **16,6 · 19,4 · 23,1 ms** | 16,6 · 18,6 · 22,9 ms |
| Leste: pior quadro | 48 ms | **147 ms, um só** | 52 ms |
| Leste: chamadas, típico · pico | 379 · 858 | **393 · 1.174** | 304 · 1.109 |
| Leste: triângulos, típico · pico | 492 · 966 mil | **488 · 1.232 mil** | 424 · 1.269 mil |
| Oeste: p50 · p95 · p99 | 16,6 · 18,6 · 23,3 ms | **16,6 · 19,8 · 24,5 ms** | 16,7 · 18,8 · 22,5 ms |
| Oeste: pior quadro | 50 ms | **38 ms** | 35 ms |
| Oeste: chamadas, típico · pico | 266 · 770 | **291 · 704** | 226 · 834 |
| Oeste: triângulos, típico · pico | 314 · 820 mil | **339 · 795 mil** | 295 · 833 mil |

| | Antes, S05 | **S06** |
|---|---:|---:|
| Luta com o guardião: p50 · p95 · p99 · pior | S03: p95 de 18,1 ms | **16,7 · 19,0 · 20,4 · 33 ms** |
| Memória do jogo, pico, 1 jogador | 2.990 MB | **3.395 MB** |
| Resposta do servidor, típica · pior | não anotada | **32 · 59 ms** |
| Engasgo ao entrar, antes de a cidade aparecer | 2,3 s | **1,8 s** |
| Servidor, pior quadro, ao carregar | não anotado | **1,5 s** |

**Leitura:** os jardins custam de 0,7 a 1,2 ms no p95 em alta. O quadro típico é o mesmo, no limite de 60 por segundo do monitor. O pico de 147 ms apareceu uma vez em quatro passagens; na primeira passagem do mesmo trecho, o pior foi 36 ms.
**Ressalva:** a corrida foi medida antes de dois ajustes pequenos, a placa do ringue e o chão da escada. Ela não foi repetida depois deles.
**Memória e rede** são do Studio neste computador, não de um celular nem da internet.

## O que ainda difere das pranchas
![Prancha e jogo](gtm03s06/01-prancha-e-jogo.jpg)

| Diferença | Nível | Quem decide |
|---|---|---|
| **Vista de lado, a ilha é um bloco comprido com pontas parecidas embaixo.** Na prancha FLANK ela sobe em degraus, com três meias-luas e várias quedas-d'água | P2 artístico, o maior | criador: muda o mapa |
| **Da chegada não se veem as meias-luas de rocha.** Na prancha ARRIVAL elas cercam o Coração | P2 artístico | criador: muda o mapa |
| O portal do Instituto não fica de frente para a chegada | P2 artístico | criador |
| Os bairros do oeste não têm os jardins em terraços da prancha | P2 artístico | criador: muda o mapa |
| A prancha LOWER FACE tem pontes de arco e anéis no ar; a galeria é um corredor só | P2 artístico | criador |
| O guardião aberto é azul e ouro; na prancha as pás são claras dos dois lados | P3 | executor |
| A câmera entra na copa de uma árvore por um segundo, e mostra parede lisa nas pontas da galeria | P3 | executor |
| Quem cai para cima sob um teto baixo fica parado até a gravidade virar; dash e gancho tiram dali | P3 | nota |

A faixa dura no horizonte do pier, anotada na S04, **não apareceu de novo**: dali o horizonte está macio.

## Pendências
- **P0:** nenhuma conhecida.
- **P1 antes de publicar:** celular de verdade; internet e salvamento reais; sons originais.
- **P2:** as cinco diferenças artísticas acima; preço das entregas curtas.

## O que não foi testado
Pessoa jogando · celular, controle e outro computador · internet e salvamento de verdade · 3 ou 4 jogadores · som por ouvido humano · duas pessoas em línguas diferentes.

## Filme
Uma tomada de 3:08, sem corte: primeira lição, avenida, galeria, teto, gancho, duas SkyLines, Instituto e guardião vencido sozinho em 30 s. É conduzido por roteiro, com os controles reais. Dash e gancho foram liberados pela ponte de teste. [Registro](../PROGRESS_VIDEO_LOG.md) · [quadros](gtm03s06/05-rota-do-filme.jpg).

## Como abrir e testar
1. Extraia o ZIP e abra o `.rbxlx` no Roblox Studio. Aperte **Play**.
2. Deixe a primeira lição acontecer. **A queda é divertida ou irrita?**
3. Ande da praça ao Instituto. **Você reconhece as pranchas?**
4. Desça à galeria e espere a gravidade virar. **Dá vontade de andar no teto?**
5. Pegue uma SkyLine. **Ela chega aonde você esperava?**
6. Enfrente o guardião. **Dá para entender quando desviar e quando bater?**
7. Em Settings, ponha a qualidade baixa. **A ilha continua a mesma?**

## Arquivos tocados
`src/gt002/client` (`FightView`, `CameraWalls`, `AdventureHud`, `SkyLook`) · `tools/art` (`IslePlan`, `Institute`) · `tools/blender/living.py` · modelo `LowerGallery` · `tests/gtreset`.
