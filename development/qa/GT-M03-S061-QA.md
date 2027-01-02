# GT-M03-S06.1 — Capital Viva, a reforma da Ilha 1

**Estado:** candidata local completa, testada no Studio por roteiro. Nada foi publicado. **Ninguém jogou ainda.**
**Gate da Ilha 1: WAITING-HUMAN.** Só o criador aprova. A S07 e a Ilha 2 continuam trancadas.
**Arquivo:** `build/GravityTown-GTM03S061-preview.zip`, com um `.rbxlx` dentro. SHA-256 do lugar: `d4b2384cf9c9f5c4a0b047021e1f68b19e15b839ed9de176fef313c751162c0c`; do ZIP: `d297b8348984e2a6ee9e33dcd6ebe9e445bdadc47998836a99a43f8c903f7b17`. Código: commit `414b42f`.
**Base:** S06, commit `2ee9d37`. O arquivo dela não mudou.
**Referências abertas:** pranchas V01 a V08, plantas T01 a T03, contrato espacial e os três vídeos do criador, usados só como técnica. Nenhum deles está no repositório do jogo.
**Ambiente:** 01/01/2027, Windows 11, Roblox Studio, RTX 3060, 16 GB.

PASS: rodou e fez o esperado. PARTIAL: existe, e falta o que a linha diz. NOT RUN: não rodou.

![Antes, à esquerda, e agora](gtm03s061/01-antes-e-depois-C01-C04.jpg)

De cima para baixo: chegada, praça para oeste, praça para leste, palácio. Mesmas câmeras do contrato.

## O que mudou
| O quê | Antes, S06 | Agora |
|---|---|---|
| Alturas | praças de 120 a 308 | de 120 a 396; o oeste sobe em degraus até o palácio |
| Casas | 24 modelos, quase todos marfim | 32 modelos, com telhados e paredes em cores por bairro |
| Marcos | os da S06 | mais torre do globo, guindaste, portal do Instituto, casas de ofício, quatro torres de embarque, refúgio do norte |
| SkyLines | 3 | 7, com quatro torres altas e um refúgio no céu |
| Embaixo da ilha | uma galeria | dois arcos ligam a galeria às bordas oeste e leste |
| Pedra, árvores, grama | pontas repetidas, copas em bola | blocos inclinados, folhas e galhos visíveis, capim, vento |
| Água | nenhuma queda vista de fora da ilha | três, cada uma com seu rio até a borda |
| Atividades novas | — | **Arraia Orbital**, no teto do refúgio, só com a cidade para cima; **carga à deriva**, nos Bonded Stores |
| Fast Mode | só “qualidade baixa”, em Settings | botão próprio, com volta na hora; guarda a silhueta e corta as sombras |

## Lista de término
| Critério | Estado | Prova e ressalva |
|---|---|---|
| Grandeza no primeiro minuto | PASS técnico; gosto do criador | C01, na imagem acima: Coração no centro, cidade alta a oeste, Instituto a leste, céu aberto. **A ponte de baixo não aparece da chegada**: a praça da ORBIT a cobre; ela se vê da borda |
| Silhueta inteira | PASS | C07, [segunda folha](gtm03s061/02-antes-e-depois-C05-C08.jpg): degraus e pontas de alturas diferentes |
| Localização e navegação | PASS | [tabela](#posições-contra-o-contrato); 29 de 29 ruas; 17 bairros; [vista de cima](gtm03s061/06-ilha-vista-de-cima.jpg) |
| Destinos altos | PASS | docas V02 e V03 usadas nos dois sentidos; palácio alcançado a pé |
| Pontes de baixo | PASS | L01 a L05 andadas com gravidade para baixo e para cima; filme, 1:59 |
| Casas reconhecíveis | PASS técnico | [avenida e encosta](gtm03s061/05-casas-avenida-e-encosta.jpg). 360 casas de 31 modelos: 20 têm uma igual entre as duas vizinhas mais próximas, nenhuma tem duas. 41 salas abertas |
| Vegetação natural | PASS | [foto](gtm03s061/07-vegetacao-alta-e-fast.jpg) e [dez segundos de vento](../../progress-videos/2027-01-01_GT-M03-S061_414b42f_v01_wind-high-and-fast.mp4). No Fast Mode o vento quase para |
| Água e iluminação | PASS | [três quedas, alta e Fast Mode](gtm03s061/03-cachoeiras-alta-e-fast.jpg). Os avisos de golpe são iguais nos dois modos |
| SkyLines | PASS no teclado | `LINES` 21/21, `ALOFT` 36/36; oito viagens, ida e volta. Controle e celular de verdade NOT RUN |
| Vida e exploração | PASS com 1 e 2 | `STONES`, `LIVING`, `PARTY`, `ALOFT`. A Arraia não paga crédito e não exige o último golpe |
| Primeiros minutos | PASS; som PARTIAL | `RETURN` 26/26, `LIVING` 31/31. Sons originais ainda sem envio |
| Sensação real, novato por 10 a 15 min | **NOT RUN** | ninguém disponível |
| Desempenho | PASS neste computador; telefone NOT RUN | [tabelas](#desempenho) |
| Projeto reproduzível | PASS | quatro portões: `12daa5b`, `191da30`, `748e877` e este; modelos próprios, com os geradores em `tools/blender` |

## Posições contra o contrato
Tolerância: 20 studs no chão, 8 na altura.

| Praça | S06 | Contrato | **Agora** | Praça | S06 | Contrato | **Agora** |
|---|---:|---:|---:|---|---:|---:|---:|
| ARRIVAL | 120 | 120 | **120** | ROOFLINE | 276 | 350 | **343** |
| ORBIT | 150 | 150 | **150** | BOND | 166 | 166 | **166** |
| ARCH | 170 | 182 | **182** | OBS | 240 | 304 | **304** |
| INST | 190 | 190 | **190** | CROSSING | 284 | 318 | **318** |
| GLASS | 206 | 230 | **230** | TRAM | 146 | 146 | **146** |
| MEADOW | 198 | 222 | **222** | PIER | 262 | 290 | **290** |
| MILL | 142 | 145 | **145** | RIGGERS | 170 | 174 | **174** |
| TANNER | 182 | 198 | **198** | KITE | 228 | 268 | **268** |
| LAKE | 226 | 260 | **265** | RUIN | 188 | 188 | **188** |
| PALACE | 308 | 400 | **396** | ARENA | 224 | 224 | **224** |
| CHIMNEY | 262 | 312 | **312** | | | | |

No chão, 19 das 21 ficam exatamente no lugar. OBS andou 12 studs e PIER andou 6, para as ruas novas caberem. LAKE, PALACE e ROOFLINE diferem de 4 a 7 na altura, para as ladeiras não passarem do que se sobe andando.

## Diferenças justificadas
- **A Arraia fica sobre o refúgio do norte**, a 58 studs do ponto pedido. Ali há um teto redondo para ficar em pé com a gravidade para cima.
- **A câmera C06 do contrato cai dentro da rocha.** A foto sai de outro ponto da mesma galeria, 98 studs a oeste.
- **A C04 fica na praça do palácio**, que agora tem casas e loja. A vista de lá ficou mais fechada que a da S06, tirada do ar.
- **O Fast Mode não tem sombras projetadas**, só uma mancha sob o corpo. É o que mais alivia o computador.
- **HARBOR_ROAD passou para o bairro do Observatório**, para as placas concordarem com o mapa.

## Defeitos achados e corrigidos no fim
O ensaio do filme serviu de inspeção. Tudo abaixo já está no arquivo.
- **Torres de embarque com a escada tapada:** sobravam 0,25 studs de passagem. As quatro foram refeitas e subidas a pé, em 2,4 s cada.
- **Rocha atravessando o piso** em 24 lugares, até 4,8 studs.
- **Terra por cima do chão de 66 pisos de loja.** Sobram 30 pontos em 90.345, com meio stud no máximo.
- **Fornos atravessando a parede** em três lojas, e vãos embaixo das lojas em ladeira.
- **Com sete linhas, uma linha bloqueada demorava a fechar.** Fecha no mesmo tempo de antes.

## Testes
| Teste | Resultado |
|---|---|
| Unitários, doze grupos | **446 de 447** |
| `ENTRY`, 1 jogador | PASS, 5 de 5, duas vezes; primeiro passo em 4,5 e 5,2 s |
| `LINES`, 2 jogadores | PASS, 21 de 21 |
| `ALOFT`, 2 jogadores, **nova**: linhas altas, carga e Arraia | PASS, 36 de 36 |
| `STONES`, 2 jogadores | PASS, 20 de 20 |
| `RETURN`, 2 jogadores | PASS, 26 de 26 |
| `LIVING`, 2 jogadores | PASS, 31 de 31 |
| `PARTY`, 2 jogadores | PASS, 35 de 35 |

Tudo nesta tabela rodou **no arquivo final**. A falha que fica é a conhecida: `Wards_Test`, entregas curtas pagam demais. É preço, decisão de vocês.

**Duas falhas que não se repetiram, P3:**
- `STONES` falhou em uma rodada de seis, em dois itens. Causa não achada; agora a suíte escreve o motivo.
- `ALOFT` registrou uma vez um aviso do próprio Roblox sobre um desenho de interface. Sem efeito visível, e ausente no arquivo final.

**O caso antigo do `GTU07` foi entendido.** O teste espera 3 segundos de relógio; com o computador muito carregado, às vezes não basta. Sozinho, passa 17 de 17. É do teste, não do jogo.

## Desempenho
Mesma máquina e mesma corrida de 60 studs por segundo que na S06, subindo pelas praças nas alturas novas. Três passagens, com a arte do arquivo final, na montagem com a ponte de teste, depois de 21 minutos de jogo.

| p95 · p99 · pior quadro, em ms | S06 | **S06.1**, três passagens |
|---|---:|---:|
| Alta, leste | 19,4 · 23,1 · 147 | **18,8 a 20,0** · 26,4 a 30,7 · 82 |
| Alta, oeste | 19,8 · 24,5 · 38 | **20,4 a 21,0** · 27,7 a 29,4 · 127 |
| Fast Mode, leste | 18,6 · 22,9 · 52 | **18,9 a 20,3** · 24,8 a 30,1 · 109 |
| Fast Mode, oeste | 18,8 · 22,5 · 35 | **19,3 a 20,1** · 26,2 a 26,8 · 110 |

O quadro típico é de 16,6 ms em tudo, no limite de 60 por segundo do monitor.

| Peso da cena, típico · pico | S06, alta | **S06.1, alta** | **S06.1, Fast Mode** |
|---|---:|---:|---:|
| Leste: chamadas | 393 · 1.174 | **609 · 1.339** | 410 · 1.112 |
| Leste: triângulos, em mil | 488 · 1.232 | **635 · 1.223** | 444 · 1.113 |
| Oeste: chamadas | 291 · 704 | **484 · 1.196** | 319 · 992 |
| Oeste: triângulos, em mil | 339 · 795 | **478 · 1.109** | 319 · 982 |
| Triângulos só das sombras, em mil | não anotado | 1.860 · 3.005 | **0** |

**O custo, sem esconder:**
- A cidade nova pesa de 30 a 40 % mais em triângulos e de 55 a 65 % mais em chamadas.
- Os quadros lentos raros ficaram de 3 a 8 ms piores. Há picos de 60 a 130 ms ao entrar num bairro.
- **A primeira passagem é pior.** Na medição anterior, com o lugar recém-aberto e outro projeto aberto, o oeste em alta deu p95 de 36,6 ms, e o leste chegou a 28,3.
- A meta do documento, p95 até 22 a 25 ms, é cumprida depois do aquecimento, não na primeira passagem.
- O Fast Mode corta um terço da cena e todas as sombras. Neste computador isso quase não muda o tempo de quadro; num aparelho fraco deve mudar, e **isso não foi medido**.

| | S06 | **S06.1** |
|---|---:|---:|
| 21 minutos andando, alta: p95 de cada minuto | não medido | **18,1 a 19,3 ms** |
| Memória nesses 21 minutos, jogo e servidor juntos | não medido | **de 5,3 para 3,9 GB: não cresce** |
| Memória do cliente, pico na entrada | 3.395 MB | **3.176 e 3.757 MB** |
| Engasgo ao entrar, antes de a cidade aparecer | 1,8 s | **2,0 e 2,2 s** |
| Servidor, pior quadro, ao carregar | 1,5 s | **1,3 e 1,4 s** |
| Resposta do servidor, típica · pior | 32 · 59 ms | **32 · 196 ms** |


No teste longo, 69 de 70 rotas a pé chegaram ao fim, nos 17 bairros, sem nenhum erro no registro. A que falta foi cortada pela virada da gravidade.

## O que ainda difere das pranchas
| Diferença | Nível | Quem decide |
|---|---|---|
| Nas pranchas, rocha e folhagem têm muito mais detalhe miúdo | P2 artístico | criador; o limite é o peso |
| Da chegada não se vê a ponte de baixo | P2 artístico | criador |
| Quem chega rápido a um bairro vê a versão simples das casas por 15 a 40 s | P2 | executor; custa memória |
| Com a Arraia muito perto, o corpo dela enche a tela por instantes | P3 | executor |
| Quem está sob um teto na virada fica nesse teto; basta andar para fora | P3 | nota |
| A câmera entra na copa de uma árvore por um segundo | P3 | executor |

## Entregas: um achado para vocês
`LENS_CASE`, da Casa do Porto ao Observatório, ficou com **104 studs e paga 340**: são 1.628 créditos por minuto. Na S06 eram 1.138. O balcão do Observatório ficou no meio do caminho novo. **Nenhum preço foi mudado.** As opções estão nas [perguntas abertas](../OPEN_DESIGN_QUESTIONS.md).

## Pendências
- **P0:** nenhuma conhecida.
- **P1 antes de publicar:** celular de verdade; internet e salvamento reais; sons originais.
- **P2:** as três diferenças acima; preço das entregas; primeira passagem por um bairro.

## O que não foi testado
Pessoa jogando · celular, controle e outro computador · internet e salvamento de verdade · 3 ou 4 jogadores · som por ouvido humano · duas pessoas em línguas diferentes · a carga voltar depois dos 300 s.

## Filme
2:28, com som real do jogo: praça, torre, quatro SkyLines, Arraia vencida sozinha em 25 s, galeria de baixo nos dois sentidos, alta e Fast Mode no mesmo ponto. É conduzido por roteiro. Até 1:59, o caminho é uma tomada só, com duas esperas cortadas. O começo das cenas finais foi posto por script. Dash e gancho foram liberados pela ponte de teste. [Registro](../PROGRESS_VIDEO_LOG.md) · [quadros](gtm03s061/04-rota-do-filme.jpg).

As fotos de antes e depois e as quedas noroeste e leste são de antes dos últimos consertos pequenos. Casas, vista de cima, queda oeste e vegetação são da arte final.

## Como abrir e testar
1. Extraia o ZIP e abra o `.rbxlx` no Roblox Studio. Aperte **Play**.
2. Na chegada, olhe em volta. **Dá vontade de subir?**
3. Siga a avenida a oeste e suba a torre ao lado da Archive Hill. Embarque para Rooftops. **A cidade parece ter andares?**
4. Vá até o refúgio do norte e espere a gravidade virar. Saia de baixo do telhado e suba. **Dá para entender a Arraia?**
5. Siga para o Observatório e o porto. **Os bairros parecem diferentes?**
6. Desça da praça do Coração à galeria de baixo e ande até os arcos. Espere a virada. **Dá vontade de andar no teto?**
7. Em Settings, ligue o **Fast Mode**. **A ilha continua a mesma?**

## Arquivos tocados
`src/gt002` (mapa, Arraia, carga, vento, Fast Mode, textos) · `src/shared` (`SkyLine`, `PlayerTraversal`) · `tools/art` · `tools/blender` · `assets/gravity-town` · `tests/gtreset`, com a suíte `ALOFT`.
