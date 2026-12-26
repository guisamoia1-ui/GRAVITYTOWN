# GT-001 — Runbook do Gravity Lab

Como abrir, jogar, testar e ajustar o protótipo. Estado e resultados: [relatório de QA](qa/GT-001-QA.md).

## Requisitos
- Windows com Roblox Studio (desenvolvido e testado na versão `0.751.0.7511605`).
- Windows PowerShell 5.1, que já vem no Windows, para reconstruir o place.
- Nenhum plugin, pacote, asset externo ou credencial.

## Abrir e jogar
1. Abra `build/GravityLab.rbxlx` no Studio (duplo clique ou **File > Open from File**).
2. Pressione **F5** (Play). O avatar nasce na zona segura e o relógio marca `Gravity UP in 01:00`. Os controles abrem quando some a mensagem `Getting ready...`, normalmente em até 3 s.

| Ação | Teclado | Gamepad | Toque |
|---|---|---|---|
| Andar / manobrar no ar | WASD | Analógico esquerdo | Joystick |
| Pular | Espaço | A | Botão de pulo |
| Prender-se / soltar-se | E | X | Botão `HOLD ON` / `LET GO` |
| Voltar ao checkpoint | R | D-pad para baixo | Botão `BACK TO SAFETY` |

Os botões da tela também aceitam clique no computador. Gamepad está mapeado, mas não foi testado.

### Roteiro de 3 minutos
1. Saia do abrigo e pare perto da âncora de cobre, junto à plataforma azul. Aperte **E**: `Holding on`.
2. Espere a virada para UP. O avatar continua preso. Aperte **E** de novo para se soltar e subir.
3. Ao passar pela abertura, manobre para o abrigo verde (Upper Dock): lá a gravidade é sempre DOWN e você pousa.
4. Quando DOWN voltar, pule pela abertura para descer. Depois entre no poço, do outro lado, para chegar à área inferior.
5. Caia para fora do mapa de propósito: em instantes você volta ao último checkpoint, com controle.

## Reconstruir o place
`src/`, `tests/` e `default.project.json` são a fonte de verdade. O `.rbxlx` é gerado: edições feitas nele pelo Studio se perdem na próxima construção.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/build-place.ps1
```

> Desde o GT-002.B o núcleo evoluiu (D-036). Reconstruir com o código atual gera um laboratório mais novo por cima do arquivo aprovado. Para refazer o aprovado, use o commit `90125c8`; para testar o núcleo atual, use `-Output` com outro caminho.

O script lê o formato de projeto do Rojo e para com erro em qualquer propriedade que não conheça. O mesmo `default.project.json` deve servir ao Rojo, mas isso **não foi validado**: Rojo não está instalado na máquina de desenvolvimento.

## Árvore de serviços
| Local no Studio | Fonte | Papel |
|---|---|---|
| `Workspace.GravityLab` | `src/world/GravityLab.model.json` | Arena graybox |
| `ReplicatedStorage.GravityLab` | `src/shared/` | Config, textos, regras puras e a simulação |
| `ReplicatedStorage.GravityLab.ClockSnapshot` | `default.project.json` | Snapshot da fase, escrito só pelo servidor |
| `ServerScriptService.GravityLabServer` | `src/server/` | Relógio e preparação dos objetos |
| `StarterPlayerScripts.GravityLabClient` | `src/client/` | HUD, destaque de âncora e placas |
| `ServerStorage.GravityLabDev` | `default.project.json` | Acelerador de fases, só no Studio |
| `ServerStorage.UnitTest` | `tests/unit/` | Testes unitários |
| `GravityLabTestServer` / `GravityLabTestClient` | `tests/integration/` | Suíte multiplayer; inerte fora dela |

O place depende de `Workspace.AuthorityMode = Server`, já gravado no arquivo. Ao copiar a árvore para outro place, ligue essa propriedade: sem ela a previsão e a proteção contra cliente adulterado deixam de existir.

## Acelerar as fases
No Studio, selecione `ServerStorage.GravityLabDev` e marque o atributo `Enabled`. `DownSeconds` e `UpSeconds` (12 e 12) passam a valer na hora. Durante um Play, troque a visão para **Server** antes. Fora do Studio esses atributos são ignorados, e clientes nunca recebem o `ServerStorage`.

## Testes
**Unitários.** Dê Play, troque para a visão **Server** e rode na Command Bar:

```lua
require(game.ServerStorage.UnitTest.RunUnitTest)()
```

**Multiplayer automático** (cerca de 2,5 min). Com o Play parado, rode na Command Bar. Abre dois clientes, joga cinco ciclos curtos e traz um terceiro cliente no meio de UP:

```lua
task.spawn(function() print(game:GetService("HttpService"):JSONEncode(game:GetService("StudioTestService"):ExecuteMultiplayerTestAsync(2, { suite = "GT001" }))) end)
```

O resultado sai no Output como `[GT001] {...}`: `failed` deve ser `0` e `problems`, vazio. Reserve cerca de 6 GB de RAM livre e feche programas pesados: com o PC sobrecarregado os tempos medidos deixam de valer.

**Dois clientes na mão:** aba **Test**, *Clients and Servers*, 2 players, **Start**.

## Ajustar valores
Tudo está em `src/shared/GravityConfig.luau`, em studs e segundos. Reconstrua depois de mudar.

| Quero… | Parâmetro |
|---|---|
| Fases mais longas ou curtas | `Cycle.DownSeconds`, `Cycle.UpSeconds` |
| Subida mais rápida ou lenta | `Motion.RiseSpeedCap`, `Motion.RiseAcceleration` |
| Queda mais rápida ou lenta | `Motion.FallSpeedCap` |
| Virada mais brusca ou suave | `Motion.TransitionRampSeconds` |
| Mais controle no ar | `Motion.AirSpeed`, `Motion.AirAcceleration` |
| Âncora mais fácil de alcançar | `Anchor.Range`, `Anchor.SeekSeconds` |

## Gravar o vídeo de aprovação
Play normal, 60/60, com o relógio sempre visível: prender-se antes da virada, continuar preso em UP, soltar-se, pousar na Upper Dock, voltar em DOWN e uma queda para fora do mapa com recuperação. Depois, a mesma virada com dois clientes lado a lado.
