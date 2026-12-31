# Linha de modelagem de Gravity Town (Blender, sem janela)

Modelos **originais**, escritos como scripts Python do Blender e versionados aqui. Nenhum asset externo, nenhum upload, nenhum asset id.

```
blender -b --factory-startup -P tools/blender/<arquivo>.py -- [NomeDoModelo ...]
```

Cada modelo vira `assets/gravity-town/models/<Nome>.gtb` (lido por `tools/art/Blend.cs`, que o põe no jogo no lugar da peça de mesmo nome), mais, quando existem, `<Nome>.far.gtb` (forma simples para longe) e `<Nome>.solids.json` (colisões simples). Com a variável `GT_PREVIEW` apontando para uma pasta, `Model.save(..., preview=[...])` também renderiza o modelo **a partir dos dados salvos**.

## Regras

| Assunto | Regra |
|---|---|
| Unidade | 1 unidade = 1 stud. Um jogador tem 5 studs de altura; porta 8–9, andar 11–13 |
| Eixos no Blender | x direita, y para trás, z para cima. A **frente** olha para −y (no jogo: +z). Origem no chão |
| Materiais | só nomes de `catalog.json` (`kit.materials`). Pedra: `IvoryStone`, `WhiteStone` (molduras), `WhiteAshlar` (blocos), `Ivory`/`IvorySand`/`IvoryBlush` (reboco). Metal: `BrassMetal` (dourado), `CopperMetal`, `EnamelTeal`. Telhado `RoofTeal`/`RoofBlue`. Luz `LampLit` (quente), `GlowTeal` (ciano). Vidro `Glass`, ou `Paint` com degradê (`kit.pane`). Pisos `MarblePaving`, `StonePaving`. Madeira `WoodDark`/`WoodLight`. Rocha `Cliff`/`CliffDark`/`CliffLight`. Folhas `Leaves` (`Model.cards`, `kit.crown`, `kit.vines`). `Paint` para qualquer outra cor (`colour=` ou `Model.tint`) |
| Chamadas de desenho | cada **família** de materiais de um modelo é uma chamada. Preferir poucos materiais; no máximo 8 famílias por casa, 10 por monumento |
| Triângulos | casa 3.500–7.000; objeto de rua 200–1.500; árvore 500–1.200; monumento até 30.000. O `.far` tem de 5 a 10 % disso e a **mesma silhueta** |
| Sombra de contato | `save(ao=..)` assa nos vértices. `tess=` parte faces grandes para a sombra ter onde morar (3,5–6 studs) |
| Colisão | `m.solid(...)` (eixos do **jogo**) ou `m.solid_frame(matriz, tamanho)` (eixos do Blender, inclinada). Caixas simples: só o que segura um jogador, um gancho ou a câmera |
| Faces invisíveis | não desenhar o que fica dentro da parede ou debaixo do chão (`skip=`) |
| Linguagem | `kit.py`: colunas com faixas de latão, arcos com moldura, balaústres, estandartes, cúpulas, jardineiras. Usar o kit antes de inventar peça nova |

Neon só em lâmpadas pequenas, fitas de luz e marcas de treino. Marfim quente com sombra, nunca branco puro.
