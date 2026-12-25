# EXTRACTION_REPORT — o que saiu dos filmes de UPTOWN

Data: 25/12/2026. Escopo: levantar, converter e documentar a arte das Fitas 01 a 04 para GRAVITYTOWN. Nenhum código de jogo foi escrito.

## Resultado

| | Quantidade |
|---|---|
| Ativos recuperados e convertidos | **136** (866 mil triângulos) |
| `READY`, importar como está | **82** |
| `ADAPT`, funciona mas pede o trabalho descrito no catálogo | **54** (24 trechos de cidade, 14 personagens, 9 de infraestrutura, 4 equipamentos, 2 objetos, 1 elevador) |
| Materiais repetíveis | **38** |
| Prioridade do GT-002 | **32** ativos: 27 `READY`, 5 `ADAPT` |
| Encaixes de peças de kit | 1.999 |
| Itens pedidos e **não encontrados** | mochila de carga, lançador de gancho |

Conferência da cobertura: as quatro cenas têm 1.663 nomes de objeto diferentes. 1.577 estão cobertos por algum ativo e 86 ficaram fora com motivo escrito. A lista completa, nome a nome, está em [source-generators/film-inventory.json](source-generators/film-inventory.json).

## Não encontrado: precisa ser criado

| Item | Situação |
|---|---|
| **Mochila de carga** | Nenhum filme tem uma. O mais próximo é `ShoulderBag`, a bolsa de ombro da June, que serve só de base visual. |
| **Lançador de gancho (grapple)** | Não existe. O gancho dos filmes é a vara de resgate `RecoveryHookPole`, que não dispara nem puxa. |
| **Esteira motorizada** | A central usa uma bancada de roletes (`DispatchConveyor`). Os roletes giram, mas não há correia. |
| Animações dos personagens | Eram feitas por código no Blender e não foram convertidas. |
| Interiores | Café, lojas da chegada e casas são fachada rasa. Só `Roof7Shop` tem interior. |
| Sons | Fora do pedido desta etapa. |

## Deixado de fora de propósito

| Item | Motivo |
|---|---|
| Protagonista: corpo, chapéu, colar, roupa e carneiro | o corpo vem de um avatar pessoal e os acessórios imitam itens de outros criadores |
| Gotas, vapor e fumaça | efeito: refazer com `ParticleEmitter` |
| Pontos de brilho das janelas e sombra passageira | truques de luz do filme |
| Cinta do cesto na feira | 112 triângulos; refazer com `TetherParts` |

## Precisa ser refeito para o jogo

- **Rosto dos personagens:** piscar, falar e olhar eram deformações do Blender. Pedem `FaceControls` ou troca de textura.
- **Toldos, cinto e rede de carga:** deformavam de forma contínua. Aqui há dois estados prontos; movimento suave pede ossos.
- **Penhasco e serras:** `CliffFace`, `SouthCity` e `ValleyHorizon` são fundo. Para caminhar, usar Terrain.
- **Luz:** `materials/lighting-atmosphere.json` traz as cores exatas do filme. As intensidades para o Roblox são ponto de partida, **não testadas**.

## Testes

| Teste | Resultado | Evidência |
|---|---|---|
| Reabrir os 136 GLBs no Blender e comparar malhas, triângulos, medidas, pivôs e material com o manifesto | PASS 136/136 | prévias em `previews/` |
| Nenhuma malha acima de 20 mil triângulos | PASS, a maior tem 16.752 | manifestos |
| Refazer 3 ativos a partir de uma cópia limpa dos geradores | PASS, manifestos idênticos | `CargoLock`, `SteelSoles`, `Roof7Shop` |
| Remontar três trechos da cidade só com a biblioteca | PASS visual | `previews/_scene-*.jpg` |
| Motor do Roblox: tamanho, faces e textura | PASS em 16 ativos de amostra | `previews/_studio-check-*.jpg` |
| Roblox: caixas de colisão recebem raycast | PASS em 13 de 13 | idem |
| Roblox: ponteiros de relógio giram no próprio eixo | PASS | `StreetPostClock` |
| Roblox: encaixes de janelas | PASS, 130 colocados e 0 faltando | `SouthStreetBuildings` |
| Janela *Import 3D* do Studio com os GLBs | **NOT RUN** | |
| Os outros 120 ativos dentro do Roblox | **NOT RUN** | |
| Playtest, física, celular e multiplayer | **NOT RUN** | |
| Personagens ligados como R15 | **NOT RUN** | |

Amostra do Roblox: `CargoBoxRoof7`, `CargoLock`, `RecoveryHookPole`, `DispatchControlPanel`, `DispatchConveyor`, `SafetyRailStreet4`, `StreetPostClock`, `VisitorBelt`, `Mara`, `MarasKiosk`, `CargoLift2`, `WindowKit`, `SouthStreetBuildings`, `Roof7Shop`, `Nico`, `WoodCrateKit`. O teste montou as malhas por `EditableMesh` num arquivo local em branco, com texturas reduzidas a 256 px. Nada foi publicado em conta alguma e o place do GT-001 não foi aberto nem alterado por esta tarefa.

As prévias e cenas são renders do Blender: provam forma e material, não provam desempenho nem física.

## Problemas conhecidos

- Colisão de prédios e pontes é aproximada (até 72 caixas por trecho). Onde o jogador anda, revisar à mão.
- `StationNet` (11 mil triângulos), `CargoNetCover` (11 mil) e `Planter` (5 mil) são pesados para o tamanho; o catálogo diz a alternativa.
- Não há LODs feitos à mão. O plano é usar `RenderFidelity = Automatic` e medir.
- Nos filmes, parte das vidraças ficava atrás da parede. Na biblioteca isso foi corrigido em `WindowKit`; os filmes não foram alterados.

## Próximo passo sugerido

Importar primeiro os 27 ativos `READY` do GT-002, a começar por `CargoBoxRoof7`, `CargoLock`, `DispatchConveyor` e `SafetyRailStreet4`, e medir no celular antes de trazer os trechos de cidade.
