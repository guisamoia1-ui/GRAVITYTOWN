# Creature Forge: modelagem, rig e animação dos bosses e mini-bosses

Cada criatura é um arquivo Python em `creatures/`. O arquivo desenha a anatomia, pinta, cria os ossos e escreve os clipes. Tudo é original e reexecutável: não há fotografia, modelo de fora, upload nem asset id. As sementes são fixas, então o mesmo comando devolve a mesma criatura.

Esta pasta não toca na linha de modelagem da cidade (`tools/blender/*.py`, `.gtb`) nem no lugar do jogo.

## Comandos

Na raiz do repositório, com o Blender 5.3 (`blender` é o caminho do executável):

```
blender -b --factory-startup -P tools/blender/creature_forge/run.py -- build GT_M06_PRISM_WOLF
blender -b --factory-startup -P tools/blender/creature_forge/run.py -- look  GT_M06_PRISM_WOLF --views hero,front,side,back --out pasta
blender -b --factory-startup -P tools/blender/creature_forge/run.py -- clip  GT_M06_PRISM_WOLF Reveal 0,1.2,2.4,4.6 --view side --out pasta
blender -b --factory-startup -P tools/blender/creature_forge/run.py -- lineup GT_B01_ORBITAL_COLOSSUS,GT_B02_ROOT_TITAN --out fila.png
blender -b --factory-startup -P tools/blender/creature_forge/run.py -- glb GT_M06_PRISM_WOLF --lod 1 --out pasta
blender -b --factory-startup -P tools/blender/creature_forge/run.py -- manifest
```

| Comando | O que faz |
|---|---|
| `build` | Grava o pacote da criatura em `assets/creature-forge/<região>/<ID>/` |
| `look` | Renderiza o modelo em pose neutra, com o avatar ao lado |
| `clip` | Renderiza um clipe nos segundos pedidos |
| `lineup` | Põe várias criaturas acordadas lado a lado, na mesma escala. `--turn -38 --beside` mostra as pequenas em três quartos com o avatar ao lado; `--wide` fixa a largura da imagem |
| `glb` | Converte o `.blend` em GLB local para outro programa. Os materiais chegam simples, só com cor de vértice |
| `manifest` | Reescreve `MODEL-MANIFEST.json`, `SITE-MANIFEST.json` e as tabelas do QA a partir dos pacotes |
| `textures` | Refaz os relevos de `assets/creature-forge/textures` |

## O pacote de uma criatura

| Arquivo | Conteúdo |
|---|---|
| `<ID>.json` | Ossos, partes por LOD, clipes, sockets, proxies, medidas e envelopes, nos eixos do jogo e em studs |
| `<ID>.lod0.cfz`, `.lod1.cfz`, `.lod2.cfz` | Malhas HIGH, MID e FAR (formato descrito em `pack.py`) |
| `<ID>.anim.cfz` | Clipes assados a 30 quadros por segundo |
| `<ID>.blend` | Coleções `RIG`, `GEO_HIGH`, `GEO_MID`, `GEO_FAR`, `DORMANT`, `PROXY`, `SOCKETS`, `PREVIEW_LIGHTS`, com uma action por clipe |
| `<ID>.hashes.json` | SHA-256 de cada arquivo |

**Eixos.** No Blender: x à direita, frente em −y, z para cima, 1 unidade = 1 stud. No jogo: frente em +z, y para cima. A raiz fica no contato com o chão e o +y dela é a normal local; nenhum clipe guarda uma direção do mundo.

## Bibliotecas

| Arquivo | Papel |
|---|---|
| `forge.py` | Geometria, pintura, ossos, sockets, proxies e níveis de detalhe |
| `motion.py` | Chaves nos ossos, pernas que seguem alvos no chão, clipes assados e envelope varrido |
| `beast.py`, `wings.py` | O que quadrúpedes e voadores têm em comum |
| `flora.py`, `reef.py`, `dune.py`, `storm.py`, `frost.py` | Matéria de cada região |
| `pack.py`, `manifest.py` | Pacotes, GLB e documentos de entrega |
| `stage.py`, `textures.py`, `pictures.py`, `probe.py` | Renders de revisão, relevos, PNG e medidas de pose |

`intent.json` guarda as medidas pedidas no dossiê e o motivo de cada desvio maior que 10 %.

## Laboratório no Roblox

```
powershell -NoProfile -ExecutionPolicy Bypass -File tools/build-creature-lab.ps1
```

O comando cria `test/creature-forge/build/CreatureForgeLab.rbxlx`, um lugar separado do jogo. Abra no Studio e dê Play. O código do laboratório está em `test/creature-forge/src`.

- Ande até a linha no chão: a criatura percebe você por distância **e** linha de visão.
- O painel troca de criatura, dá Play e Reset, alterna FULL e FAST, mostra os outros clipes, os proxies e os quatro campos locais.
- **F** simula o ataque voluntário. O índice do painel (`PREPARED`, `NOT YET`, `UNKNOWN`) decide se ele é aceito. Nada sofre dano.
- **H** esconde o painel.
