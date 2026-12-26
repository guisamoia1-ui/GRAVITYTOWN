# IMPORT_GUIDE — como levar os ativos ao Roblox Studio

Convenção: 1 unidade = 1 stud. Frente do ativo = `-Z` (LookVector). Trechos de cidade mantêm os eixos do mapa do filme (norte = `-Z`, leste = `+X`); o manifesto diz qual é o caso em `frontAxis`.

## 1. Importar o GLB

Abra o 3D Importer do Studio, escolha `Nome.glb` e confira:

| Opção | Valor |
|---|---|
| Scale Unit | **Studs** |
| World Forward / World Up | Front / Top |
| Merge Meshes | desligado (as peças móveis são malhas separadas) |
| Set Pivot to Scene Origin | ligado |
| Upload to Roblox | decisão da equipe: cria assets permanentes na conta ou no grupo que estiver escolhido |

Mantenha os nomes das malhas: o manifesto liga tudo pelo nome.

## 2. Aplicar o manifesto

Coloque [`UptownAsset.luau`](source-generators/roblox/UptownAsset.luau) como ModuleScript e rode na Command Bar, em modo Edit:

```lua
local UptownAsset = require(game.ServerStorage.UptownAsset)
local problems = UptownAsset.apply(workspace.CargoLock, manifestJson) -- manifestJson = texto de CargoLock.json
print(#problems, problems)
```

`apply` põe pivô em cada peça, cria caixas de colisão invisíveis, attachments, tags e os atributos `MotionType`, `MotionAxis`, `MotionMin` e `MotionMax`, e devolve a lista de diferenças de tamanho. Lista vazia = importação na escala certa. As malhas ficam sem colisão própria; quem colide são as caixas da pasta `Collision`.

## 3. Texturas

- **A (atlas):** a textura já está dentro do GLB. Nada a fazer.
- **B (materiais repetidos):** crie uma vez, para cada pasta de `materials/`, um `SurfaceAppearance` com o mesmo nome da pasta (`BrickRed`, `WoodCrate`…) e guarde todos numa Folder. Depois: `UptownAsset.dress(model, manifestJson, folder)`. O UV já repete no tamanho certo. `MaterialVariant` também serve para `Part` comum: use `studsPerTile` do JSON do material.
- `WindowLit_A/B/C`: usar a mesma imagem como cor e como mapa emissivo. `CargoNet`: `AlphaMode = Transparency`.
- Peças `neon`, `glass`, `text` e `plain` não têm textura: `apply` põe cor e material.

## 4. Encaixes (+C)

Prédios grandes não trazem as janelas e casas dentro da malha: `Nome.placements.json` lista onde clonar peças de kit (`WindowKit`, `HouseKit` e outras). Importe os kits, rode `apply` e `dress` neles, junte todos numa Folder e:

```lua
local count, missing = UptownAsset.place(library, placementsJson, workspace.SouthStreetBuildings.Origin.CFrame, workspace.City)
```

## 5. Personagens (D)

São 15 malhas com os nomes do R15 e pivô na junta. Dois caminhos: ligar com `Motor6D` nos attachments (rápido, bom para NPC parado ou com pouco gesto) ou refazer o esqueleto com skinning. O rosto é fixo.

## 6. Animar uma peça

O pivô já está no eixo certo, então basta girar em torno dele:

```lua
local drum = workspace.CargoLock.Drum
drum:PivotTo(drum:GetPivot() * CFrame.fromAxisAngle(drum:GetAttribute("MotionAxis"), math.rad(angle)))
```

Estado, dono e resultado (OPEN/LOCKED, hora, carga presa) pertencem ao servidor; o modelo só mostra.

## 7. Desempenho

- Nenhuma malha passa de 20 mil triângulos, o limite do importador. A maior tem 16.752.
- `RenderFidelity = Automatic` em tudo que não for close. `CastShadow = false` em argolas, parafusos e fios.
- Trechos `architecture/` e pontes: ligar StreamingEnabled e importar por partes. Os marcados como fundo não precisam de colisão.
- Os orçamentos de celular e de multiplayer ainda não foram medidos: ver [EXTRACTION_REPORT.md](EXTRACTION_REPORT.md).
