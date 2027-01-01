# GT-M03-S03 — Combate, Driftlings e Training Guardian

**Estado:** candidata local, testada no Studio por roteiro. Nada foi publicado. **Ninguém jogou ainda.**
**Arquivo:** `build/GravityTown-GTM03S03-preview.zip`, com um `.rbxlx` dentro. SHA-256 do lugar: `a74aad502bd2968b2f6a5bc348e3269569933610abe33cf33d55b9ec6161d8ad`; do ZIP: `232a382a101a697c035059c42e5422fb2cd8e23392924089e1f032abe8c8000b`. Código: commit `293ea5b`.
**Base:** S02, commit `25a964e`. O arquivo dela não mudou.
**Referência aberta:** prancha GT-P03-BOSS-01, seis quadros: aproximação, aviso, desvio, núcleo aberto, pulso de campo e ajuda entre amigos. A GT-P03-BOSS-02, dos guardiões regionais, foi lida e **não** foi feita: ela espera a aprovação da Ilha 1.
**Ambiente:** 01/01/2027, Windows 11, Roblox Studio, RTX 3060, 16 GB.

PASS: rodou e fez o esperado. PARTIAL: existe, e falta o que a linha diz. NOT RUN: não rodou.

## O que já existia e foi mantido
O guardião, os Driftlings, o cartão de prontidão, a luta em grupo, os dois pulsos, a ajuda ao amigo, o recibo e o prêmio já funcionavam. **Vida, dano e recompensa não mudaram.** A S03 tratou do que faltava: dava para lutar, mas não dava para *ler* a luta.

## O que mudou
![Prancha e jogo](gtm03s03/01-prancha-e-jogo.jpg)

| Pedido | O que foi feito | Resultado |
|---|---|---|
| Aviso por forma, silhueta e contraste | o guardião fecha numa bola e o olho fica âmbar; no chão aparece a pista do salto, com bordas e setas: [pista](gtm03s03/02-pista-do-salto.jpg) | PASS |
| A pista é o golpe de verdade | largura tirada do alcance real do salto; antes, a linha era mais fina que o golpe | PASS, teste unitário e `PARTY` |
| Última chance de sair | a mira trava um instante antes do salto: 0,28 s no guardião, 0,25 s no Driftling; a pista muda de cor | PASS. **Hipótese CR-0.2**, ver perguntas |
| Janela de ataque clara | as quatro conchas abrem em X e o núcleo fica exposto: [núcleo](gtm03s03/03-nucleo-aberto.jpg) | PASS |
| Pulso de campo anunciado | círculo azul-petróleo com setas subindo 1,6 s antes; só quem está na luta flutua | PASS |
| Ajuda ao amigo | um círculo mostra onde ficar, do tamanho da distância real de 7 studs: [ajuda](gtm03s03/04-ajuda-ao-amigo.jpg) | PASS |
| Entrada e descanso | placa com o nome no portão, faixa SAFE ENTRY no chão e duas torres de descanso, que o gancho alcança | PASS |
| Modelo próximo da prancha | guardião refeito no Blender: conchas de marfim, aros dourados, núcleo azul-marinho. [Antes e depois](gtm03s03/05-antes-e-depois.jpg) | PASS técnico; a arte é com vocês |
| Filme contínuo | 54 s, uma tomada, dois jogadores | [filme](../../progress-videos/2027-01-01_GT-M03-S03_293ea5b_v01_guardian-together.mp4) |

## Os estados, com os números do servidor
| Estado | O que se vê | Training Guardian | Driftling |
|---|---|---:|---:|
| NOTICE | acorda e olha para alguém | 1,2 s | 0,7 s |
| GATHER | bola fechada, olho âmbar, pista no chão | 1,05 s | 0,95 s |
| mira travada | a pista para de seguir | últimos 0,28 s | últimos 0,25 s |
| LEAP | salta pela pista e passa 5 studs do alvo (Driftling: 4) | 0,42 s | 0,36 s |
| golpe | alcance de 5,2 studs do centro (Driftling: 3,4) | 24 de dano | 18 de dano |
| REST, se acertou | recolhe-se | 0,6 s | 0,7 s |
| **OPEN, se errou** | conchas em X; cada golpe vale o dobro | **2,4 s** | **1,9 s** |
| PULSE | círculo e setas 1,6 s, depois 1,35 s para cima | em 68% e 34% da vida | não tem |
| Caído | 8 s, ou um amigo a até 7 studs por 1,4 s | volta com 55 de vida; ajudado, 80 | não derruba |

O servidor decide alvo, mira, acerto e dano. O cliente só desenha.

## Situações
| Situação | Resultado |
|---|---|
| Luta sozinho | PASS |
| Luta a dois: convite, aceite, chamada, 1.550 de vida | PASS, `PARTY` e filme |
| Ninguém entra na luta sem dizer sim; só o líder chama, e só no portão | PASS, `PARTY` |
| Prêmio por participar, não pelo último golpe; quem fica parado não recebe | PASS, `PARTY` |
| Um recibo por vitória, sem repetir | PASS: +80 e um recibo cada |
| Queda, ajuda e volta | PASS |
| Sair e voltar | PASS, `RETURN`, na memória do Studio |
| Gancho até a torre de descanso | PASS: HOOKED, LEDGE, GROUNDED |
| Grupo de três e de quatro | **NOT RUN** |

## Defeitos achados e corrigidos
- A linha do salto era mais estreita que o golpe: quem saía dela ainda apanhava.
- A mira seguia o jogador até o fim; o desvio dependia de sorte.
- O círculo do pulso não aparecia, e o erro se repetia a cada quadro.
- As torres de descanso não aceitavam o gancho.
- A placa do portão ficava atrás de uma trepadeira.

## O que ainda difere da prancha
| Diferença | Nível | Onde tratar |
|---|---|---|
| A área do amigo caído é um círculo, não uma faixa | nenhum | acompanha a distância real |
| O golpe do jogador continua simples, sem as ondas grandes do quadro 4 | P3 | S06 |
| A câmera fica atrás do jogador e às vezes o corpo cobre o guardião | P3 | S06 |
| Sons provisórios | P1 do som | escuta e autorização de vocês |

## Testes
| Teste | Resultado |
|---|---|
| Unitários, doze grupos | **408 de 409** |
| Equipe e guardião, 2 jogadores (`PARTY`) | PASS, 35 de 35 |
| SkyLines, 2 jogadores (`LINES`) | PASS, 21 de 21 |
| Ilha viva, 2 jogadores (`LIVING`) | PASS, 31 de 31 |
| Salvar e voltar, 2 jogadores (`RETURN`) | PASS, 26 de 26, na memória do Studio |
| Entrada, 1 jogador (`ENTRY`) | PASS, 5 de 5; primeiro passo em 4,1 s |

`PARTY`, `LINES`, `ENTRY` e o grupo GTRESET rodaram no arquivo final. Os demais rodaram em montagens da mesma etapa; depois delas só mudaram a posição da placa do portão e um teste.

**A falha que fica** é a conhecida: `Wards_Test`, entregas curtas pagam demais. É preço, decisão de vocês.

## Desempenho
Gráfico alto, mesma máquina, corrida de 60 studs por segundo, segunda passagem.

| | S02 | **Agora** |
|---|---:|---:|
| Leste: p50 · p95 · p99 | 16,7 · 18,6 · 22,8 ms | **16,6 · 19,5 · 29,0 ms** |
| Leste: pior quadro | 47 ms | **103 ms** |
| Leste: chamadas, típico · pico | 385 · 823 | **356 · 850** |
| Oeste: p50 · p95 · p99 | 16,6 · 19,3 · 25,2 ms | **16,6 · 19,0 · 26,1 ms** |
| Oeste: pior quadro | 115 ms | **48 ms** |
| Terraço calmo: p95 · p99 | não medido | **17,8 · 18,4 ms** |
| **Durante a luta: p95 · p99** | não medido | **18,1 · 18,6 ms** |
| Durante a luta: chamadas, típico · pico | não medido | **316 · 521** |

**Leitura:** a luta quase não pesa. O quadro típico é o mesmo da S02; os piores quadros variam de uma corrida para outra, e a S06 mede de novo.

## O que não foi testado
- Nenhuma pessoa jogou: se a luta é justa e divertida é com vocês.
- Grupo de três e quatro, celular, controle, outro computador, internet e salvamento de verdade.

## Como testar em 5 minutos
1. Vá ao **Training Guardian**, atrás do Instituto. **A placa explica o lugar?**
2. Aperte `E` no portão e leia o cartão. **Ele ajuda a decidir se você vai?**
3. Espere a pista aparecer, saia de lado e ataque quando ele abrir. **Pareceu justo?**
4. Quando as setas subirem, espere o pulso. **Deu tempo de entender?**
5. Com um amigo, caia de propósito. **Ajudar dá emoção?**

## Arquivos tocados
`src/gt002` (`CreatureRules`, `Creatures`, `CreatureLook`, `FightMarks`, `AdventureHud`, placas) · `assets/gravity-town/models` (oito modelos) · `tools/blender` (`guardian.py`, `terrace.py`) · `tools/art` · `tests`.
