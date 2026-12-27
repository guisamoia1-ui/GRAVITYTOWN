# Uptown Functional Alpha — como abrir e testar

> Candidatas locais da fila E–J. **Nenhuma está publicada**; o place privado continua com a build C. As builds e os hashes estão no [manifesto](../build/BUILD_MANIFEST.md).
> No Studio o progresso fica só na memória daquela sessão e some ao parar o Play.
> **Para a build K** use o [roteiro de 30 a 45 minutos](GT-U06-RUNBOOK.md): licenças, equipamentos, cargas e história. Este guia continua valendo para as ruas e os bairros.

## Jogar
1. Abra a build mais nova do manifesto no Studio e dê **Play**.
2. Faça o primeiro turno, uns 3 minutos. No fim vem a licença **Certified Courier**, que libera o trabalho dos bairros novos. As ruas já estão abertas antes disso.
3. No menu (≡), **MAP OF UPTOWN** mostra os bairros abertos. Escolha um para o guia levar até lá.
4. No Dispatch, role o quadro até **Rope for the Loft**.

**O que vale olhar**
- A subida pela coluna em UP e a descida em DOWN, ao lado da torre. A escada coberta serve nas duas fases.
- Virar a gravidade no meio da coluna: a rede tem de segurar.
- Apertar **BACK TO SAFETY** longe de casa: volta ao checkpoint do bairro, não ao começo.
- `VISUALS` no menu, em baixa e alta.

## Rodar os testes
Unitários, com o Play ligado, no console do **servidor**:
```lua
for _, n in { "UnitTestGT002", "UnitTestGTU01", "UnitTestGT004U", "UnitTestGT005", "UnitTestGTU02A" } do local r = require(game.ServerStorage[n].Run)() print(n, r.passed, "/", r.run) end
```
Os bairros com suíte: `ROOFLINE`, `TANNERS_STEPS`, `CHIMNEY_ROW`, `KITE_GREEN`, `TRAMSHED`, `MILLRACE`, `GLASSHOUSE_TERRACES`, `APOTHECARY_WALK`, `WATERSTAIR`, `LONG_PIER`, `RIGGERS_REST`, `BONDED_STORES`, `WHITE_STAIRS`, `ARCHIVE_HILL`, `OBSERVATORY_QUAY`. Um bairro inteiro, com dois jogadores e um que entra tarde (2 a 3 minutos), com o Play **parado**, na barra de comandos:
```lua
local r = game:GetService("StudioTestService"):ExecuteMultiplayerTestAsync(2, { suite = "WARD", ward = "ROOFLINE" }) print(r.total - r.failed, "/", r.total)
-- a pé por todos os bairros abertos, um cliente, cerca de um minuto por bairro:
local t = game:GetService("StudioTestService"):ExecuteMultiplayerTestAsync(1, { suite = "TOUR" }) print(t.total - t.failed, "/", t.total)
```
As outras suítes: `GT005`, `GT004U`, `GTU01`, `GT002LOOP`, `GT002ART`, `GT001`. Espere as janelas de uma sessão sumirem antes de abrir outra.

## Medir o custo de desenho
Com o Play ligado, no console do **cliente**. São 3 a 4 minutos; o resultado aparece nos atributos de `ReplicatedStorage.ViewCost`:
```lua
game.ReplicatedStorage.GravityTown:SetAttribute("Quality", "HIGH") game.ReplicatedStorage:SetAttribute("ViewCost", "ALL")
```

## Verificar as plantas, sem Studio
```powershell
powershell -ExecutionPolicy Bypass -File tools/check-wards.ps1
```

## O que ainda precisa de gente
Celular físico · Data Store real, que exige publicar com autorização · jogador novo sem instrução · gamepad.
