# GT-U06 — manifesto dos equipamentos (build K)

Modelos originais da MISTERS Studio, desenhados por código em [`EquipmentKit.cs`](../../tools/art/EquipmentKit.cs) e refeitos a cada build. Nada foi importado de terceiros, gerado por serviço externo ou enviado ao Roblox como asset. A prancha [REF-K01](../../references/boards/REF-K01-uptown-equipment.png) é conceito; estes são os modelos.

![Os seis equipamentos, de costas, de frente, de lado e em dois ângulos](../../development/qa/gtu06/equipment-models.jpg)

*Linhas: Mk II, Linekeeper, Mk III, Fragile Cradle, Freight Harness, Windrunner. Colunas: costas, frente, lado direito, três quartos de costas, três quartos de frente. Feito com a própria geometria, fora do jogo; as fotos no avatar estão no [QA](../../development/qa/GT-U06-QA.md).*

| ID | Modelos | Lugar, membro R15 | Malhas | Triângulos | Limite | De onde veio o desenho |
|---|---|---|---:|---:|---:|---|
| `MK2` | `GearMk2` | pulso, `RightLowerArm` | 1 | 806 | 1.200 | REF-K01 01, REF-004 D e o Mk II das builds A a J |
| `LINEKEEPER` | `GearLinekeeper` | cintura, `LowerTorso` | 1 | 1.573 | 1.800 | REF-K01 02 e os cintos dos nossos filmes (`VisitorBelt`, `CarabinerSmall`) |
| `MK3` | `GearMk3` | pulso, `RightLowerArm` | 1 | 1.194 | 1.200 | REF-K01 03: o Mk II com mostrador duplo, alavanca e bobina |
| `FRAGILE_CRADLE` | `GearCradle` | costas, `UpperTorso` | 2 (corpo e vidro) | 2.200 | 2.500 | REF-K01 04, `CargoLock` |
| `FREIGHT_HARNESS` | `GearFreight` + `GearFreightPack` | costas, `UpperTorso` | 2 | 1.228 + 494 | 2.500 | REF-K01 05, `CargoBoxRoof7`, `CargoLock` |
| `WINDRUNNER` | `GearWindrunner` + `GearWindrunnerRings` | peito, `UpperTorso` | 2 | 1.298 + 320 | 2.500 | REF-K01 06, na versão compacta do avatar pequeno |

**Conjunto mais pesado** (Mk III, Linekeeper, Cradle, Windrunner): 6.585 triângulos em 6 malhas. Limite: 8.000 triângulos e umas 6 chamadas de desenho por pessoa.

**Cargas próprias:** `CrateFragile` 746, `CrateHeavy` 828 e `ParcelFragile` 106 triângulos.

## O que se mexe
| Peça | O que muda, e de onde vem |
|---|---|
| Mk II e Mk III | a luz acende enquanto a pessoa manobra no ar |
| Linekeeper | a placa e as luzes dizem **OPEN** ou **LOCKED** pelo estado real do avatar; o cabo só aparece preso a uma argola |
| Fragile Cradle | o pacote frágil vai sob a cúpula, e a luz acende. Com outro tipo de carga, o berço sai das costas até a entrega |
| Freight Harness | sem carga, leva um rolo de lona; com uma caixa, ela entra na armação. Com carga frágil, a armação sai das costas até a entrega |
| Windrunner | os anéis giram mais rápido durante a subida, com a luz acesa e dois fios de vento atrás |

## Regras
- São só figura: sem massa, colisão, toque ou consulta. O efeito vive em [`Gear.luau`](../../src/gt002/shared/Gear.luau) e [`GearStats.luau`](../../src/shared/GearStats.luau).
- Cada peça estica de 0,6 a 1,5 vez para caber no membro de quem veste. Corpos muito diferentes do padrão ficam com folga ou aperto, nunca deformados.
- Onde o aparelho não consegue montar malhas, [`PlainGear.luau`](../../src/gt002/client/PlainGear.luau) desenha a mesma silhueta com peças simples.
