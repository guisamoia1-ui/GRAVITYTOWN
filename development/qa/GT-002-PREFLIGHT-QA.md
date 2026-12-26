# GT-002 — Preflight do GT-001 e preparação da arte

> **Histórico.** Descreve o commit `90125c8`. O estado atual está no [QA do GT-002.B](GT-002B-QA.md): B2 corrigido, entregas implementadas e `layout.json` renomeado para `districts/old-uptown.json`.

**Data:** 2026-12-26 · **Commit testado:** `90125c8` · **Ambiente:** Windows 11, Roblox Studio 0.751, RTX 3060, 16 GB
**Etapa:** preparação artística isolada. Contratos, economia, melhoria e HUD de entrega **não foram implementados**: aguardam a decisão sobre o gate do GT-001.

| Build | Conteúdo | SHA-256 |
|---|---|---|
| `build/GravityLab.rbxlx` | GT-001 aprovado, sem alteração | `742e16f2…bf29054` |
| `build/GravityTown-GT002.rbxlx` | GT-001 + camada de arte, ainda sem entregas | `0c188dce…1dcb09` |

## 1. Preflight do GT-001
Na build aprovada, reconstruída nesta branch com o mesmo hash:

| Verificação | Resultado | Evidência |
|---|---|---|
| Reconstrução | PASS | Hash idêntico ao aprovado |
| Testes unitários | PASS | 33/33 |
| Suíte multicliente (2 clientes + 1 tardio) | PASS | 46/46: G01–G09 e G12–G15 |
| G10 e G11 | Não repetidos | Valem os resultados do [QA do GT-001](GT-001-QA.md) |
| Celular físico | **NOT RUN** | O executor não tem aparelho |
| Gamepad físico e internet real | **NOT RUN** | Sem equipamento e sem publicação |

**O gate continua aberto.** A decisão é dos criadores (seção 6).

## 2. Defeito encontrado e corrigido: a arte prejudicava quem entrava
A primeira versão montava as malhas no servidor. A suíte do GT-001 rodada com a arte caiu para 42/46: o recém-chegado perdia a primeira ancoragem.

| Versão | Rodadas curtas em que a ancoragem foi mantida | Relógio do recém-chegado |
|---|---|---|
| Sem arte | 5 de 5 | Estável |
| Malhas enviadas pelo servidor | 1 de 7 | Oscilava por 3 a 9 s |
| Malhas montadas em cada cliente (atual) | 4 de 4 | Estável |

Causa: enquanto o motor enviava as malhas, os dados da simulação caíam para cerca de 1 kbps (o normal ali é de 3 a 4). Agora o servidor replica só marcadores leves, e cada cliente monta as peças a partir de 2,96 MB de dados do próprio place.

## 3. Defeito encontrado no GT-001, ainda aberto: GT-001-B2 (P2)
**Sintoma:** ao entrar, o jogador pode esperar até 8 s em `Getting ready...`, em vez de cerca de 3 s. Depois disso joga normalmente.
**Causa:** o servidor só republica seu relógio quando o erro passa de 0,1 s (`EPOCH_TOLERANCE` em `src/server/GravityService.luau`). Um engasgo de 0,07 s fica sem correção, e o cliente se julga atrasado sem estar (mediu −0,012 s, com o servidor 0,070 s defasado).
**Frequência:** 3 de 5 suítes completas com a arte, e 1 de 5 rodadas curtas sem ela. Nas 3 suítes completas sem a arte não ocorreu. Os clientes de teste dividem a máquina com o servidor, o que favorece engasgos.
**Correção proposta:** `EPOCH_TOLERANCE = 0.02`. Em cópia de teste, com engasgo forçado, a defasagem caiu de 0,075 s para 0,002 s e a suíte passou com 46/46. A rodada equivalente com o valor atual também passou, então a correção pede mais rodadas depois de aplicada.
**Por que não foi aplicada:** altera o código aprovado do GT-001 com o gate aberto. Será o primeiro item da implementação, se os criadores liberarem.

## 4. Matriz A
Suíte de arte: **29/29** com dois clientes e um tardio. Testes unitários da arte: **9/9**.

| ID | Resultado | Evidência e ressalvas |
|---|---|---|
| A01 | PASS | Clone limpo gera hash idêntico. Os três clientes montam 35/35 malhas |
| A02 | PASS do executor | [Comparação com as fitas](gt002/art-vs-vhs.jpg). Falta a aprovação dos criadores |
| A03 | **FAIL** (intermitente) | 35.670 linhas de visão das âncoras sem diferença; nenhuma peça sólida em 6 volumes de voo e passagem. A suíte do GT-001 alterna 45/46 e 46/46 por causa do GT-001-B2 |
| A04 | NOT RUN | Peças prontas: massa do avatar inalterada, uma caixa por jogador e nada sobra ao remover. Falta ancorar, voar e renascer com carga |
| A05 | PASS | As duas placas iguais ao HUD em todos os quadros, na virada, nos três clientes (ciclo acelerado). No ciclo real de 60 s, conferido por imagem |
| A06 | NOT RUN | Cada cliente vê a caixa e o cadeado certos. Depende dos contratos |
| A07 | NOT RUN | Depende dos terminais e da carga em jogo |
| A08 | NOT RUN no celular | Só desktop medido, abaixo |
| A09 | PASS | Nenhum ID enviado ao Roblox. GLBs, build do GT-001 e vídeos sem alteração |

D01–D12: todos **NOT RUN**.

### Desempenho no desktop
Mesma sessão e mesma câmera, com e sem a arte:

| Vista | FPS | Draw calls | Triângulos |
|---|---|---|---|
| Dispatch | 60 / 60 | 30 / 25 | 18.631 / 16.667 |
| Quiosque da Mara | 60 / 60 | 37 / 25 | 20.843 / 16.107 |
| Roof 7 | 60 / 60 | 24 / 11 | 19.972 / 134 |
| Vista geral | 60 / 60 | 139 / 31 | 41.216 / 17.264 |

Cada célula mostra com / sem a arte. O Studio limita a 60 FPS, então a tabela não mede a folga. As peças aparecem de 3 a 5 s depois de entrar. **Não há medição em celular.**

## 5. Registro por modelo
Todos os 12 obrigatórios vêm dos GLBs originais. Posições em `src/gt002/art/layout.json`; recortes e materiais em `src/gt002/art/catalog.json`.

| Modelo | Uso | Triângulos | Observação |
|---|---|---|---|
| CargoBoxRoof7 | Integrado como peça, sem jogo | 1.340 | Só para a rota Roof 7 |
| WoodCrateKit | Integrado como peça, sem jogo | 1.276 | Só a CrateMedium, com etiqueta própria |
| CargoLock | Integrado como peça, sem jogo | 1.160 | OPEN e LOCKED, sempre a partir da pose base |
| CarabinerSmall | Integrado como peça, sem jogo | 280 | No arnês |
| DispatchConveyor | Integrado | 1.948 | Parede norte do abrigo |
| DispatchTray | Integrado | 704 | Sobre o balcão, sem caixa parada |
| SafetyRailStreet4 | Integrado | 568 | Três módulos sob a âncora, sem colisão |
| GravityFlipBoard | Integrado | 1.332 | Números fixos retirados; texto segue o relógio |
| GravityReturnBoard | Integrado | 952 | Idem |
| MarasKiosk | Integrado | 4.646 | Colisão simples própria |
| Roof7Shop | Adaptado | 19.838 | Frente, balcão e toldo; o original tem 28.210 |
| StationSignsA | Parcial | 432 | Só ROOF 7 DELIVERIES e CLIP IN; o resto cita recursos futuros |

Originais simples, por não existirem na biblioteca: o arnês e o dial de pulso do Mk II (REF-004 D e REF-009 D).

**Diferenças para as fitas:** materiais com menos relevo e brilho (só a textura de cor foi usada), luz menos dourada e lâmpadas amareladas demais. Ficam para a revisão visual única.

**Imagens:** [Dispatch](gt002/art-dispatch.jpg) · [Mara](gt002/art-mara.jpg) · [Roof 7](gt002/art-roof7.jpg) · [caixa Roof 7, LOCKED](gt002/art-cargo-locked.jpg) · [caixote, OPEN](gt002/art-crate-open.jpg) · [Mk II e placa](gt002/art-wrist-and-boards.jpg) · [cliente separado](gt002/art-two-clients-and-late.jpg)

## 6. Teste em celular físico (GT-001-T1), para os criadores
O celular só abre experiências que estão no Roblox. Por isso este teste exige que **vocês** enviem o place como experiência **privada**; o executor não publica nada.

**Preparar (uma vez)**
1. Abra `build/GravityLab.rbxlx` no Studio.
2. **File > Publish to Roblox**, crie uma experiência nova e deixe-a **privada**.
3. No celular, com a mesma conta, abra o app do Roblox e entre na experiência.
4. Se o Studio recusar alguma configuração ao publicar, pare e mande a mensagem. A build nunca foi testada fora do Studio.

**Executar (cerca de 6 minutos, celular na horizontal)**

| # | Faça | Certo se | Resultado |
|---|---|---|---|
| 1 | Entre e espere | `Getting ready...` some em até 8 s | |
| 2 | Ande e pule | Joystick e pulo respondem sem cobrir o relógio | |
| 3 | Vá até a âncora de cobre e toque em `HOLD ON` | Prende na primeira tentativa e o polegar alcança o botão | |
| 4 | Espere a virada para UP | Continua preso; o aviso é legível | |
| 5 | Toque em `LET GO` e manobre | Sobe suavemente e a câmera não gira sozinha | |
| 6 | Pouse na plataforma verde de cima | Fica em pé na área segura | |
| 7 | Espere DOWN e desça pela abertura | Desce sem travar | |
| 8 | Toque em `BACK TO SAFETY` | Volta ao último checkpoint | |
| 9 | Jogue mais um ciclo completo | Sem engasgos, enjoo ou calor excessivo | |

**Anotar:** modelo do celular, sistema, Wi-Fi ou 4G e, se possível, uma gravação da tela. Para o FPS: menu do Roblox > **Settings** > **Performance Stats**.

## 7. Reproduzir
```powershell
powershell -ExecutionPolicy Bypass -File tools/build-gt002.ps1
```
Com o place aberto em Play, na barra de comando do servidor:
```lua
require(game.ServerStorage.UnitTest.RunUnitTest)()
require(game.ServerStorage.UnitTestGT002.Run)()
```
Suítes multicliente, em modo de edição, uma de cada vez e com alguns segundos entre elas (`GT002ART` ou `GT001`):
```lua
local r = game:GetService("StudioTestService"):ExecuteMultiplayerTestAsync(2, { suite = "GT002ART" })
print(r.total, r.failed)
```
Se a chamada voltar sem resultado, a sessão anterior ainda estava fechando: feche as janelas de teste e repita. Isso não conta como aprovação.
