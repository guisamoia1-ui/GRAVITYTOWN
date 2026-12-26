# UPTOWN — topologia dos distritos exploráveis

> **Proposta de produção do GT-005 (26/12/2026), a validar pelos criadores.** Executa a [D-056](../DECISION_LOG.md) e a [direção de mundo jogável](UPTOWN_PLAYABLE_WORLD.md). Só Clockgate existe hoje. Nenhum outro bairro foi construído, e nenhuma data é prometida aqui.
> Os IDs vivem em [`CityMap.luau`](../src/gt002/shared/CityMap.luau). Nomes podem mudar até o bairro abrir; os IDs, não.

![Mapa em escala](maps/uptown-topology.png)

[Fonte editável do mapa](maps/uptown-topology.html). A escala é a do jogo: 200 studs são 12,5 s andando.

## 1. O que muda
Hoje as casas do horizonte são cenário em volta da praça. Nesta topologia, **cada silhueta tem um endereço futuro**: ou vira um bairro de verdade, ou sai quando o bairro chega. Nenhum bairro entra só para encher a vista. Todos precisam responder às cinco perguntas:

1. Quem mora ali e do que vive?
2. O que um entregador faz ali que não faz em nenhum outro lugar?
3. Como se chega e se volta a pé, por baixo de um telhado, em qualquer fase?
4. Que atalho a gravidade abre em UP, e qual em DOWN?
5. Por que voltar depois da primeira visita?

## 2. Distritos e bairros

| Bairro (`wardId`) | Quem vive ali | Finalidade jogável, só dali | Estado |
|---|---|---|---|
| **OLD UPTOWN** | | | |
| `CLOCKGATE` | Mara, a central, o relojoeiro, o mercado | Primeiro turno, contratos curtos, equipamento | `PLAYABLE_OPEN` |
| `TANNERS_STEPS` | Famílias dos entregadores, em ladeiras e escadas | Porta a porta: achar o número da casa, várias caixas numa volta só; a casa do jogador no futuro | `HORIZON_ONLY` |
| `TRAMSHED` | Condutores e mecânicos do bonde | Triagem: escolher e ordenar a carga que chega; primeira carga a dois | `HORIZON_ONLY` |
| `MILLRACE` | Moleiros e a oficina das rodas d'água, abaixo da praça | Carga pesada que **desce**: rota rápida em DOWN e volta longa; caminho alternativo para o porto | `HORIZON_ONLY` |
| **UPPER DISTRICT** | | | |
| `ROOFLINE` | Cordoeiros, remendadores de rede, moradores dos telhados | Primeira travessia, primeira licença, escolher entre rua, telhado e queda | `PLANNED`, próximo |
| `CHIMNEY_ROW` | Padeiros, ferreiros, limpadores de chaminé | Entrega quente, contra o relógio; segundo caminho entre Old Uptown e o Upper | `HORIZON_ONLY` |
| `KITE_GREEN` | Hortas de telhado e fabricantes de pipas | Planar: rotas largas em que controlar o corpo no ar vale mais que velocidade | `HORIZON_ONLY` |
| **HANGING GARDENS** | | | |
| `GLASSHOUSE_TERRACES` | Jardineiros das estufas | Carga viva, que precisa ficar coberta; ler onde há telhado | `HORIZON_ONLY` |
| `APOTHECARY_WALK` | Boticários e pesquisadores | Encomendas de vários ingredientes em bairros diferentes | `HORIZON_ONLY` |
| `WATERSTAIR` | Guardiões dos canais | Exploração vertical e o atalho mais alto dos jardins | `HORIZON_ONLY` |
| **CLOUD HARBOR** | | | |
| `LONG_PIER` | Estivadores e tripulações | Horários: carga que chega e parte com as aeronaves | `HORIZON_ONLY` |
| `RIGGERS_REST` | Quem conserta cabos e mastros | Resgate e manutenção em altura, cooperativo quando existir | `HORIZON_ONLY` |
| `BONDED_STORES` | Fiscais e armazéns | Carga longa entre distritos, com licença do porto | `HORIZON_ONLY` |
| **SKY CAPITAL** | | | |
| `WHITE_STAIRS` | Repartições, praças, gente de passagem | Chegada à capital; cartas com protocolo e vários destinatários | `HORIZON_ONLY` |
| `ARCHIVE_HILL` | Arquivistas | Histórias da cidade: encomendas que explicam a gravidade | `HORIZON_ONLY` |
| `OBSERVATORY_QUAY` | Astrônomos | Marco final de Uptown e a vista do Zenith | `HORIZON_ONLY` |

Dezesseis bairros não são dezesseis cópias do quarteirão atual. O [masterplan](UPTOWN_MASTERPLAN.md) exige cinco distritos conectados no U-GATE; quantos bairros de cada um entram nele é decisão dos criadores.

## 3. Regras de conexão
- **Dois caminhos para cada distrito.** A cidade é uma malha, não uma fila. Old Uptown liga ao Upper por Roofline e por Chimney Row; o porto se alcança pelo alto ou por Millrace; jardins e porto se ligam pela High Line.
- **Todo limite de bairro tem três travessias:** a pé e coberta (vale sempre), subida em UP, descida em DOWN. As duas últimas usam a mesma coluna, com rede em cima e embaixo, para que a virada no meio do voo nunca prenda ninguém.
- **Coberto é seguro** (D-044) vale em toda a cidade.
- **Sem portal, cutscene ou teleporte** no lugar da travessia.
- **Estrada fechada se diz fechada.** O portão aparece com obra e placa; nenhum marcador aponta para um lugar que não existe.
- **Licença abre bairro novo; nunca fecha a volta para casa.**

## 4. Alturas: o que a física permite
A subida em UP é limitada a 26 studs/s. Uma fase inteira de 60 s sobe no máximo 1.560 studs. As altitudes de [DISTRICTS.md](DISTRICTS.md) não cabem como studs reais:

| Distrito | Altitude no lore | Tempo de subida se fossem studs | Altura jogável proposta |
|---|---:|---:|---:|
| Upper District | +150 | 6 s | 70 a 150 |
| Hanging Gardens | +800 | 31 s | 200 a 330 |
| Cloud Harbor | +2.000 | 77 s, mais que uma fase | 180 a 270 |
| Sky Capital | +5.000 | 192 s, mais de três fases | 340 a 540 |

**Proposta:** manter os números do lore em placas, mapas e falas, e construir nas alturas da última coluna. Distância real vem de rua e travessia, não de tubo vazio. Os criadores decidem (seção 8).

## 5. Do horizonte ao bairro
Posições tiradas de [`Horizon.cs`](../tools/art/Horizon.cs), build C. "Sai" quer dizer que a silhueta é retirada no mesmo marco em que o bairro real entra, para nunca haver cidade em dobro.

| Silhueta de hoje (x, z, topo) | Vira | Quando sai |
|---|---|---|
| Terraços 12 e 16 (−209, −106, −18) e (−376, −80, 22) | Alicerces de `ROOFLINE` | GT-U02.A |
| Terraço 13 (−289, 77, −2) | Fica como encosta abaixo de Roofline; sai com `KITE_GREEN` | depois |
| Elevador 6 (−416, −143, 164) | `Vine Lift`, para os jardins | Hanging Gardens |
| Elevador 5 (−417, 104, 150) | `Harbor Line`, para o porto | Cloud Harbor |
| Terraço 15 (−239, −248, 38) e elevador 2 | `CHIMNEY_ROW` | Upper District, segunda parte |
| Terraço 43 (−499, −17, 70) | `KITE_GREEN` | Upper District, terceira parte |
| Terraço 11, com moinho (−178, 120, −34) | `MILLRACE` | expansão de Old Uptown |
| Terraço 42 (−389, −262, 74) | `GLASSHOUSE_TERRACES` | Hanging Gardens |
| Terraços 14 e 41 (−237, 229, 26) e (−389, 224, 62) | `LONG_PIER` | Cloud Harbor |
| Capital branca (−640, 0, 150) | Recua para `WHITE_STAIRS` (−850 a −1.000) quando Kite Green entrar | Upper District, terceira parte |
| Demais terraços e pontes, a leste e ao fundo | Continuam horizonte, sem promessa | — |

A fala do Nico no mirante ("That road isn't open yet") continua honesta. No GT-U02.A ela muda junto com a rua.

## 6. Como a cidade cresce sem pesar
Medido na build C, no computador de desenvolvimento ([QA](../development/qa/GT-004U-QA.md)): até **292 draw calls** e **378 mil triângulos** na pior vista, 72 MB de texturas, 24 MB de dados de arte no arquivo e 6,2 s para montar a cidade. Nada disso foi medido em celular. Somar outro bairro igual, tudo carregado ao mesmo tempo, dobraria a conta. Por isso:

| Camada | O que tem | Onde mora | Quando carrega |
|---|---|---|---|
| **Regras** | colisores, zonas, redes, anéis, balcões, checkpoints | Servidor, por bairro | Sempre: são caixas simples (o blockout de Roofline inteiro tem cerca de 260) |
| **Rua** | arquitetura detalhada, placas, moradores | Cliente, pacote de arte por bairro | Ao entrar no bairro ou na travessia dele |
| **Silhueta** | o bairro visto de longe, em uma ou duas malhas | Cliente | Sempre que a rua não estiver carregada |

- **Setor = bairro.** O pacote de arte passa a ter o nome do bairro, e a travessia é o tempo de carregar: a escada coberta leva 17 s, e a subida, 4 s. O pacote precisa estar pronto antes da menor delas, ou começar quando o jogador chega ao portão.
- **A troca nunca toca na regra.** Colisão, anel e rede existem mesmo sem a arte (já é assim no modo simples, D-053).
- **Orçamento inicial por bairro**, a confirmar em aparelho: até 150 draw calls e 200 mil triângulos dentro dele; 25 draw calls e 15 mil triângulos como silhueta; 30 MB de texturas próprias, reaproveitando os materiais da cidade.
- **Limites do mundo.** Hoje são uma caixa única: ±90 studs e teto em 120. Roofline fica fora dela. A proposta é uma caixa por bairro mais uma por travessia, com a mesma função pura testada. Aumentar a caixa única deixaria quem cai a leste da praça caindo por muito mais tempo antes do resgate.
- **Um servidor, um relógio.** A cidade planejada tem cerca de 1.450 × 1.100 studs: cabe em um place contínuo. Dividir em servidores só se a medição obrigar, e com prova de que carga, posição e fase atravessam juntas.

**Riscos ainda abertos:** a geração de malhas por código continua bloqueada em jogos publicados até o dono permitir (D-053); montar um pacote durante o jogo pode causar engasgos e nunca foi medido; `StreamingEnabled` está ligado, mas todo o mapa é persistente hoje.

## 7. Ordem de produção
1. **GT-U02.A:** Roofline, com a [travessia já testada em blockout](../development/GT-U02A-CROSSING-PLAN.md). Primeiro teste real de pacote por bairro.
2. Resto do Upper District: Chimney Row (segundo caminho) e Kite Green.
3. Um bairro novo de Old Uptown no meio disso, para a cidade não crescer só para cima. Sugestão: Tanner's Steps.
4. Hanging Gardens, Cloud Harbor e Sky Capital nos marcos GT-U03 a GT-U05, sem mudança no [roadmap](../PROJECT_ROADMAP.md).

Downtown continua fora até o U-GATE.

## 8. O que os criadores precisam decidir
1. As alturas jogáveis no lugar das altitudes literais (seção 4).
2. A forma da cidade: malha com dois caminhos por distrito, crescendo para oeste.
3. Os nomes e a finalidade de cada bairro (seção 2), principalmente os que não vieram da direção original: todos, menos os cinco distritos, Clockgate e Roofline, são sugestões minhas.
4. Se Old Uptown ganha um bairro novo antes dos jardins.
