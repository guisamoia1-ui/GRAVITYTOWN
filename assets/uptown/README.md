# Biblioteca visual UPTOWN

Modelos, materiais e geradores que vieram dos quatro filmes de UPTOWN (Fitas 01 a 04), preparados para o Roblox Studio. É só arte: não há regra de jogo, rede, economia nem física de gravidade aqui.

![Rua de chegada remontada só com esta biblioteca](previews/_scene-rua.jpg)

| Arquivo | Para quê |
|---|---|
| [ASSET_CATALOG.md](ASSET_CATALOG.md) | os 136 ativos e 38 materiais, um por linha, com a prioridade do GT-002 no começo |
| [EXTRACTION_REPORT.md](EXTRACTION_REPORT.md) | o que está pronto, o que falta adaptar, o que não existe e o que foi testado |
| [IMPORT_GUIDE.md](IMPORT_GUIDE.md) | passo a passo no Studio |
| [ORIGINALS.md](ORIGINALS.md) | cenas originais dos filmes, com tamanho e SHA-256 |

## Pastas

- `architecture/`, `infrastructure/`, `equipment/`, `transport/`, `characters/`, `props/`: uma pasta por ativo, com `Nome.glb` (malha e, quando há, atlas), `Nome.json` (manifesto: medidas, pivôs, colisão, pontos de encaixe, movimento, origem) e às vezes `Nome.placements.json` (onde repetir peças de kit).
- `materials/`: 38 materiais repetíveis e a luz dos filmes em `lighting-atmosphere.json`.
- `previews/`: uma imagem por ativo, folhas por categoria (`_sheet-*`), cenas remontadas (`_scene-*`) e capturas do Studio (`_studio-check-*`). As duas primeiras colunas de cada prévia mostram os estados; a terceira compara com um avatar de 5 studs.
- `source-generators/film/`: código que modelou os filmes. `source-generators/export/`: receitas que geram esta pasta. `source-generators/roblox/`: `UptownAsset.luau`, que aplica o manifesto no Studio.

## Refazer um ativo

Precisa do Blender 5.3 e das fontes Arial Black, Georgia e Segoe Print instaladas no Windows. A partir desta pasta:

```
blender -b --factory-startup -P source-generators/export/gt_export.py -- --lote gt002 --only CargoLock --saida C:/temp/out --tmp C:/temp/tmp
```

Lotes: `gt002`, `props`, `transport`, `arch`, `infra`, `chars`. Depois, `python source-generators/export/gt_catalog.py` refaz o catálogo e `gt_sheets.py` (com Pillow) refaz as folhas.
