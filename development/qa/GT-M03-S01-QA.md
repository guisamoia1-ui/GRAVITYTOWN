# GT-M03-S01 — Primeira inversão, estabilizador, som e poses

**Estado:** candidata local, testada no Studio por roteiro. Nada foi publicado. **Ninguém jogou nem ouviu ainda.**
**Som: PARTIAL.** O jogo toca sons provisórios. Oito sons originais estão prontos para vocês ouvirem; nenhum foi aprovado, enviado ou ligado ao jogo.
**Arquivo:** `build/GravityTown-GTM03S01-preview.zip`, com um `.rbxlx` dentro. SHA-256 do lugar: `2e2ef727809981dd517472c163e91f77a21b0de6dd77457028cb2b290c7759ac`; do ZIP: `9bc928bfe2e65cc21ad58eba33ab294565424d8ef9ce4f8ee02f0794ddb32d5b`. Código: commit `7583b5c`.
**Base:** S00, commit `f783d8b`. O arquivo dela não mudou.
**Referências abertas:** plano mestre 03 no commit `24af414`, pranchas FEEL-01 (poses) e FEEL-02 (lição), Gravity Flow e folha de sons.
**Ambiente:** 31/12/2026 e 01/01/2027, Windows 11, Roblox Studio, RTX 3060, 16 GB.

PASS: rodou e fez o esperado. PARTIAL: existe, e falta o que a linha diz. NOT RUN: não rodou.

## O que mudou
![Antes, agora e prancha](gtm03s01/01-poses-antes-agora.jpg)

| Pedido | O que foi feito | Resultado |
|---|---|---|
| Uma primeira subida que se sente no corpo | campo pessoal, um mortal para a frente, contínuo, e a descida | PASS: [quadro a quadro](gtm03s01/02-mortal.jpg) |
| O agente entrega o estabilizador | módulo na mão dele, voa até o cinto e acende | PASS: [entrega](gtm03s01/03-estabilizador.jpg) |
| Segunda subida, elegante | a mesma força, de pé, com direção | PASS: terceira linha da folha acima |
| Liga e desliga, grátis e salvo | botão no menu, só com apoio seguro; desligado dirige 15 % menos no ar | PASS |
| Poses da prancha | soltar, subir, dirigir, dash, gancho e pouso | PASS na forma: [dash e pouso, de lado](gtm03s01/04-dash-e-pouso.jpg). O gosto é de vocês |
| Sino a 10 e a 3 segundos, e a onda da virada | [torre em Archive Hill](gtm03s01/05-torre-do-sino.jpg), que balança com o toque; onda curta na câmera e no som, só a céu aberto | PASS na função, **PARTIAL no som** |
| Câmera atrás de colunas | a câmera passa por ela; sem espaço, aparece o contorno | PASS: [contorno](gtm03s01/06-atras-da-coluna.jpg) |
| Filme único com o som real | 54 s sem corte | [filme](../../progress-videos/2026-12-31_GT-M03-S01_7583b5c_v01_first-inversion.mp4) |

**Tempo:** cerca de 25 segundos entre pisar na luz e ganhar o dash; o primeiro anel vem 2 segundos depois.

**Não mudou:** força da gravidade, relógio de 60 s, velocidade do dash, colisões, preços e recompensas. O mortal e as poses são imagem: o corpo físico não gira.

## Situações da lição
| Situação | Resultado |
|---|---|
| Pular no meio do mortal | PASS: de 93° a de pé em 0,25 s, desce devagar, com módulo e dash |
| Morrer no meio; repetir; parar | PASS: nada preso, nenhum prêmio repetido |
| Movimento reduzido, com corpo R6 | PASS: inclinação de até 19°, sem mortal, mesma lição |
| Desligar no ar | PASS: recusado |
| Sair e voltar com ele desligado | PASS: continua desligado |
| Dois jogadores, um com e outro sem | PASS: 0,85 sem bônus, e 1 com o bônus do Mk1 |
| Quem já jogou antes | PASS: tem o módulo, nada foi apagado |
| Tela de toque, celular emulado, deitado e em pé | PASS **só como emulação**; depois disso saiu uma dica repetida, sem nova foto |

## Som
| Momento | Hoje, provisório | Candidato, à espera de vocês |
|---|---|---|
| 10 s antes | sino grave | `GT_BELL_WARN`, 3,40 s |
| 3 s antes | segundo toque | `GT_BELL_CONFIRM`, 1,60 s |
| virada para cima · para baixo | varredura | `GT_SHIFT_UP` · `GT_SHIFT_DOWN`, 1,45 s |
| começo da subida | sopro | `GT_ASCEND`, 0,78 s |
| módulo no cinto | encaixe | `GT_STABILIZER_ON`, 0,86 s |
| dash | sopro curto | `GT_AIR_DASH`, 0,48 s |
| planar | não toca | `GT_AIR_GLIDE`, 4 s, emenda |

Os candidatos foram feitos por cálculo, neste repositório: sem gravação, biblioteca, gerador pago ou upload. Estão em [assets/audio/candidates](../../assets/audio/candidates/); os dados, no [manifesto](../../assets/audio/MANIFEST.json).

| Medida do som do jogo | Resultado |
|---|---|
| Pico na virada | sino −12,1 dB, segundo toque −12,8, virada −14,8: sem estouro |
| Intervalo entre os toques, medido no filme | 7,0 e 3,0 s, sem toque duplo |
| Seis viradas seguidas, quatro a céu aberto | a onda dura 1,3 s e volta a zero em todas; objetos de som entre 92 e 102, sem crescer a cada virada |
| Debaixo de um teto | nenhuma onda; só um som distante |
| Tirar e pôr o som no meio da virada | nada fica abafado |

## O que ainda difere das pranchas
| Diferença | Nível | Onde tratar |
|---|---|---|
| Os sons são provisórios | P1 do som | vocês ouvem e autorizam o envio |
| O agente entrega o módulo de pé; na prancha ele se ajoelha e o encaixa | P3 | S05, com os NPCs |
| O agente fica ao lado de um poste de amarração, que a prancha não tem | P3 | o poste evita que ele flutue nas viradas |
| O corpo é o avatar de quem joga, com a roupa dele | nenhum | é o jogo |

## Testes
Todos no arquivo final, salvo onde a linha diz outra coisa.

| Teste | Resultado |
|---|---|
| Unitários, doze grupos | **395 de 396** |
| Entrada, 1 jogador (`ENTRY`) | PASS, 5 de 5; 54 toques de 54 chegaram; primeiro passo em 4,7 s |
| Ilha viva, 2 jogadores (`LIVING`) | PASS, 31 de 31. Na primeira rodada, 29 de 31 (`V01` e `V02`, os primeiros pedidos). Causa provável: atraso, com o PC copiando arquivos grandes. Repetida uma vez, com o PC livre, passou inteira |
| Equipe e guardião, 2 jogadores (`PARTY`) | PASS, 34 de 34 |
| Salvar e voltar, 2 jogadores (`RETURN`) | PASS, 26 de 26, na memória do Studio; três verificações novas, do estabilizador |
| Plantas e caminhos dos 17 bairros (`check-wards`, `check-walks`) | PASS |
| Textos (`check-strings`) | PASS, 2.972 textos |

**A falha que fica** é a conhecida: `Wards_Test`, entregas curtas pagam demais. É preço, decisão de vocês, e o teste não foi afrouxado.

**Defeitos achados jogando o roteiro, e corrigidos:** os passantes atravessavam o disco da lição; a placa do treino cobria o nome do bairro; a dica aparecia duas vezes no celular; o avatar sumia atrás de uma coluna, e a primeira correção pintava o corpo mesmo à vista.

## Desempenho
Gráfico alto, mesma máquina e mesma corrida de 60 studs por segundo, uma volta de cada, na versão de trabalho do mesmo dia.

| | S00 | **Agora** |
|---|---:|---:|
| Leste: p50 · p95 | 16,6 · 18,6 a 19,4 ms | **16,7 · 19,2 ms** |
| Leste: p99 · pior | 20,7 a 26,4 · 36 a 122 ms | **22,9 · 46 ms** |
| Leste: chamadas, típico · pico | 342 a 392 · 764 a 1.130 | **371 · 778** |
| Leste: triângulos, típico · pico | 430 a 501 · 816 a 1.433 mil | **451 · 936 mil** |
| Oeste: p95 · p99 | 18,9 a 19,8 · 23,2 a 28,1 ms | **18,8 · 24,3 ms** |
| Oeste: triângulos, típico · pico | 286 a 312 · 895 a 998 mil | **311 · 818 mil** |

**Leitura:** igual à S00.

## O que não foi testado
- Nenhuma pessoa jogou: se o mortal diverte ou enjoa é com vocês.
- Som por ouvido humano, com fone ou no celular.
- Celular, controle, outro computador, internet de verdade, salvamento real.
- Grupo de 3 e 4 pessoas.

## Como testar em 5 minutos
1. Extraia o ZIP, abra o `.rbxlx` no Studio, ponha o **fone** e aperte **Play**.
2. Pise na luz e não aperte nada. **O mortal diverte, ou enjoa?**
3. Receba o módulo e suba de novo, andando no ar. **Deu para sentir a diferença?**
4. Fique na praça até a virada. **O sino avisa a tempo?**
5. Abra o menu, desligue o estabilizador e espere a próxima virada. **Vale a pena existir?**
6. Ouça os oito arquivos de `assets/audio/candidates`. **Quais servem?**

## Arquivos tocados
`src/gt002/client`, `src/gt002/server/Adventure`, `src/gt002/shared` · `src/shared` (aparência e direção no ar) · `assets/gravity-town/models` (agente, sino, torre, poste) · `assets/audio` · `tools/audio`, `tools/art`, `tools/blender` · `tests`.
