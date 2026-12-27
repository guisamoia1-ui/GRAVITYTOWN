# GT-U06 — roteiro de teste da build K (30 a 45 minutos)

> Candidata **local**, não publicada. Abra `build/GravityTown-GTU06-preview.rbxlx` no Roblox Studio. No Studio o progresso vive só na memória e some ao parar o Play.
> A cidade é a mesma da build J. O que muda é **por que** andar nela: cinco licenças, seis equipamentos, três jeitos de carregar e uma história.

## Parte 1. Do zero, sem ajuda (10 minutos)
Dê **Play** e jogue como quem nunca viu o jogo.

| Olhe | A pergunta |
|---|---|
| O primeiro turno | Ficou claro o que fazer? Em algum momento você parou sem saber para onde ir? |
| A licença Certified Courier | Quanto tempo levou? A meta era de 3 a 6 minutos |
| ≡ › **LEDGER** › LICENCES | Dá para entender o que falta para a próxima licença sem alguém explicar? |
| ≡ › **LEDGER** › STORY | A frase da página escrita dá vontade de escrever a próxima? |

## Parte 2. Com tudo na mão (15 minutos)
Pare o Play. Para não esperar uma hora, cole isto na **barra de comandos**, ainda em modo de edição, e dê Play de novo. É só para este teste: feche o arquivo **sem salvar** no fim.

```lua
local s = Instance.new("Script") s.Name = "PlaytestStart" s.Source = [=[local PS = require(script.Parent:WaitForChild("GravityTownServer"):WaitForChild("Profile"):WaitForChild("ProfileService")) local L = require(game.ReplicatedStorage:WaitForChild("GravityTown"):WaitForChild("Licenses")) local function give(p) local a repeat task.wait(0.2) a = PS.getAccount(p) until a a.credits, a.reputation, a.shiftSkipped = 9000, 70, true for i = 2, #L.Order do a.licenses[L.Order[i]] = os.time() end PS.changed(p) end game.Players.PlayerAdded:Connect(give) for _, p in game.Players:GetPlayers() do task.spawn(give, p) end]=] s.Parent = game.ServerScriptService
```

Você começa com as cinco licenças e 9.000 Credits, sem nenhum equipamento. Em ≡ › **EQUIPMENT** escolha uma peça e use **SHOW ME THE WAY**: o guia leva até quem vende.

| Equipamento | Onde | O que tentar | A pergunta |
|---|---|---|---|
| Mk II, 300 Cr | Dispatch, no começo | Corrigir o rumo no ar, em UP | Sentiu diferença? |
| Linekeeper, 650 Cr | Halyard & Daughter, na Roofline | Ficar a uns 13 passos de uma argola e segurar. Depois sem ele | A argola longe demais virou caminho? O cabo aparece? |
| Mk III, 1.100 Cr | Quillon's Apothecary, em Apothecary Walk | A mesma curva do Mk II | Vale o preço? |
| Fragile Cradle, 1.300 Cr | The Seed Store, em Glasshouse Terraces | **Seedlings**, de Rooflight Station: pule de alto de propósito, com e sem o berço | Entendeu por que o pagamento caiu? |
| Freight Harness, 1.800 Cr | Warehouse Nine, em Bonded Stores | **Harbor Flour**, do moinho: subir em UP com e sem | A carga pesada pesa na mão? |
| Windrunner, 2.800 Cr | The Observatory | Qualquer elevador em UP | Dá para sentir que você sobe mais rápido que a cidade? |

Duas encomendas expressas: **Sky Letter**, em White Stairs, e **The True Hour**, no observatório. O relógio aparece no cartão.

## Parte 3. O corpo e a tela (5 minutos)
- Olhe o seu avatar de frente, de lado e de costas com as quatro peças. Alguma atravessa o corpo ou flutua? Diga qual avatar usa.
- Na aba **Test › Device**, escolha um celular e abra EQUIPMENT e LEDGER deitado e em pé. Isto é emulação: não diz nada sobre um celular de verdade.

## Parte 4. A decisão
1. Ganhar uma licença muda a vontade de continuar?
2. Alguma peça parece só um número maior? Qual?
3. O preço de alguma está errado? Para cima ou para baixo?
4. O fim do capítulo, com Cordelia e Mara, deixa você querendo saber o que é o endereço que não existe?

Anote o que quebrou, com a hora e o lugar. Prints ajudam.

## O que só vocês podem testar
Celular físico, com FPS e temperatura · Data Store real, que exige autorizar uma publicação · internet entre máquinas · alguém que nunca jogou. Nada disso está aprovado por este roteiro.

## Para repetir os testes automáticos
Com o arquivo aberto em edição, na barra de comandos:
```lua
local r = game:GetService("StudioTestService"):ExecuteMultiplayerTestAsync(2, { suite = "GTU06" }) print(r.total - r.failed, "/", r.total)
-- a jornada inteira do zero, no relógio real: mais de meia hora
local j = game:GetService("StudioTestService"):ExecuteMultiplayerTestAsync(1, { suite = "JOURNEY", gear = true }) print(table.concat(j.diary, "\n"))
```
