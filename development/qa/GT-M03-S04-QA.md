# GT-M03-S04 — Mundo vivo, lugares e Pulso Orbital

**Estado:** candidata local, testada no Studio por roteiro. Nada foi publicado. **Ninguém jogou ainda.**
**Arquivo:** `build/GravityTown-GTM03S04-preview.zip`, com um `.rbxlx` dentro. SHA-256 do lugar: `72a4f4e82b0d96a7498f87e5576adc823dc0c23a129a96428426b62d8fca43fb`; do ZIP: `ba67c3d428a2bb82485c581db938b8b1284a003bd11d510134857f190de68f16`. Código: commit `1f02c3f`.
**Base:** S03, commit `d29d6d1`. O arquivo dela não mudou.
**Referência aberta:** prancha GT-P03-POI-01, seis quadros: chegada, mercado até o Instituto, corrente de telhados, galeria inferior, observatório secreto e mirante do porto. Também a GT-P03-EVENT-01, do Pulso Orbital.
**Ambiente:** 01/01/2027, Windows 11, Roblox Studio, RTX 3060, 16 GB.

PASS: rodou e fez o esperado. PARTIAL: existe, e falta o que a linha diz. NOT RUN: não rodou.

## O que já existia e foi mantido
As 21 praças, a galeria inferior, a corrida dos telhados, os encontros, o Pulso Orbital e o Exploration Index. **O mapa não foi redesenhado.** A S04 tratou do que faltava: razões para ir a praças que só tinham vista, e saber para que lado ir.

## O que mudou
![Prancha e jogo](gtm03s04/01-prancha-e-jogo.jpg)

| Pedido | O que foi feito | Resultado |
|---|---|---|
| Três a cinco famílias reutilizáveis e completas | **pedras de órbita**: seis, cada uma alcançada de um jeito (vista, gancho, salto com dash, gravidade virada) | PASS, `STONES` |
| Andar **de fato** na face inferior com gravidade UP | quem está na galeria quando a cidade vira fica de pé no teto, anda, lê uma pedra lá em cima e volta ao chão quando a gravidade desce: [teto](gtm03s04/04-teto-da-galeria.jpg) | PASS, `STONES` e filme |
| Glifo de observação | o mapa antigo da galeria tem seis órbitas vazias; cada pedra lida acende a sua | PASS |
| Novato vê o destino e escolhe a rota | uma placa por praça, 21 ao todo, com os nomes das praças vizinhas e da SkyLine | PASS, conferidas por posição |
| Praças mais fracas | Riggers' Rest ganhou um mastro que se sobe: [mastro](gtm03s04/03-mastro-dos-riggers.jpg); Tramshed, uma pedra no telhado da estação; Kite Green, uma ilhota: [ilhota](gtm03s04/05-ilhota-de-kite-green.jpg) | PASS |
| Skyport sem viagem falsa | no fim do Long Pier há lunetas, uma pedra e um portão fechado que diz que as rotas ainda não abriram: [pier](gtm03s04/06-fim-do-pier.jpg) | PASS |
| Chegar à SkyLine a pé | caminho calçado da praça central até a [estação](gtm03s04/02-estacao-da-praca.jpg), e outro da estação do Instituto até a rua | PASS, filme |
| Cena densa medida à parte | com o Pulso ligado, dentro e fora dele | PASS, tabela |

## As seis pedras
| Pedra | Onde | Como se chega |
|---|---|---|
| Orbit of the Heart | mirante de Archive Hill | a pé |
| Orbit of the Roofs | telhado da estação, Tramshed | gancho |
| Orbit of the Mast | topo do mastro, Riggers' Rest | gancho e dois saltos |
| Orbit of the Wind | ilhota a oeste de Kite Green | salto com dash |
| Orbit of Far Islands | fim do Long Pier | a pé |
| Orbit of the Ceiling | teto da galeria inferior | só com a gravidade para cima |

**O que dão:** uma linha no Exploration Index e, com as seis, o título em texto Reader of Orbits. **Não dão crédito nem força.** O servidor confere quem é, qual pedra e onde a pessoa está.

## Situações
| Situação | Resultado |
|---|---|
| Ler de longe, ou mandar um nome inventado | PASS: recusado |
| Ler duas vezes | PASS: conta uma vez, repete o texto |
| Ler a do teto estando no chão | PASS: recusado |
| Dois jogadores: cada um vê as suas | PASS |
| A gravidade vira enquanto se anda no teto | PASS: volta ao chão, sem dano |
| Pulso Orbital com 1 e 2 pessoas; entrar tarde; alguém sair; repetir | PASS, `LIVING` |
| Pulso para quem não entrou | PASS: nada muda para a pessoa |
| Sair do jogo e voltar | PASS, `RETURN`, na memória do Studio |
| Pulso com 3 e 4 pessoas | **NOT RUN** |

## Quanto se anda
Entre praças vizinhas, correndo: de 5,5 a 24,4 segundos. As primeiras ruas, a partir da chegada: 10 a 11 s. Da placa da praça central até o Instituto, pela SkyLine: **17 segundos**.

## Defeitos achados e corrigidos
- **A estação da praça central não tinha caminho.** Ficava atrás de uma casa; só se chegava passando por dentro de uma loja. Uma casa mudou de lugar e a rua se abriu.
- A saída da estação do Instituto dava num barranco de grama, sem caminho.
- O gancho não alcançava o telhado da estação de trem: o corpo batia no degrau de cima.
- Do deque do mastro não dava para subir ao topo; agora há dois degraus.

## O que ainda difere da prancha
| Diferença | Nível | Onde tratar |
|---|---|---|
| No fim do pier, a grama invade o piso do mirante | P2 | S06 |
| Uma faixa clara de borda dura no horizonte, vista do pier | P2 | S06 |
| A galeria tem menos flores e lanternas que a prancha | P3 | S06 |
| As placas têm palavras, não desenhos | P3 | S05, com a versão em português |
| Bonded Stores tem a SkyLine, e nenhuma atividade própria | P3 | criador decide |

## Testes
| Teste | Resultado |
|---|---|
| Unitários, doze grupos | **411 de 412** |
| Pedras e galeria, 2 jogadores (`STONES`) | PASS, 20 de 20 |
| Ilha viva e Pulso, 2 jogadores (`LIVING`) | PASS, 31 de 31 |
| SkyLines, 2 jogadores (`LINES`) | PASS, nenhuma falha |
| Equipe e guardião, 2 jogadores (`PARTY`) | PASS, 35 de 35 |
| Salvar e voltar, 2 jogadores (`RETURN`) | PASS, 26 de 26, na memória do Studio |
| Entrada, 1 jogador (`ENTRY`) | PASS, 5 de 5; primeiro passo em 4,4 s |

Tudo nesta tabela rodou **no arquivo final**. A falha que fica é a conhecida: `Wards_Test`, entregas curtas pagam demais. É preço, decisão de vocês.

## Desempenho
Gráfico alto, mesma máquina, corrida de 60 studs por segundo, segunda passagem. Medido na montagem anterior aos dois caminhos novos.

| | S03 | **Agora** |
|---|---:|---:|
| Leste: p50 · p95 · p99 | 16,6 · 19,5 · 29,0 ms | **16,7 · 18,5 · 24,3 ms** |
| Leste: pior quadro | 103 ms | **44 ms** |
| Leste: chamadas, típico · pico | 356 · 850 | **388 · 932** |
| Oeste: p50 · p95 · p99 | 16,6 · 19,0 · 26,1 ms | **16,7 · 18,7 · 23,5 ms** |
| Oeste: pior quadro | 48 ms | **58 ms** |
| **Pulso, assistindo ao lado: p95 · p99** | não medido | **18,2 · 19,1 ms** |
| **Pulso, participando: p95 · p99** | não medido | **18,1 · 18,4 ms** |

**Leitura:** na primeira passagem, com tudo chegando, o pior quadro foi de 170 ms no leste. Com o Pulso ligado a cidade continua lisa. A S06 mede de novo no arquivo final.

## O que não foi testado
- Nenhuma pessoa jogou: se dá vontade de procurar as pedras é com vocês.
- Pulso com 3 e 4, celular, controle, outro computador, internet e salvamento de verdade.

## Como testar em 5 minutos
1. Na praça central, leia a placa e siga até a SkyLine. **Deu para achar sem ajuda?**
2. Solte no Instituto e desça até a rua. **Ficou claro para onde ir?**
3. Vá a Riggers' Rest e suba no mastro com o gancho. **Valeu a subida?**
4. Desça à galeria sob a praça central e espere a gravidade virar. **Andar no teto é bom ou confunde?**
5. Abra o índice, aba EXPLORE. **Você sabe qual é a próxima pedra?**

## Arquivos tocados
`src/gt002` (`ExplorationRules`, `Discovery`, `Undercroft`, `StoneLook`, `AscensionGuide`, `AdventureHud`, textos, placas) · `assets/gravity-town/models` (onze modelos) · `tools/blender/wayside.py` · `tools/art` (`Isle`, `IslePlan`) · `tests`.
