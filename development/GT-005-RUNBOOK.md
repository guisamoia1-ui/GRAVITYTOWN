# GT-005 — como testar o progresso salvo

> Build **D**: `build/GravityTown-GT005-preview.rbxlx`. **Candidato, não publicado.** O place privado continua com a build C.
> No Studio, o jogo salva só na memória daquela sessão. O Data Store real do Roblox **ainda não foi testado** e só entra em uso se a build D for publicada, o que depende de autorização.

## O que há de novo
- **O progresso fica guardado:** Credits, Reputação, Mk II, licenças, entregas feitas e o ponto do primeiro turno. Quem volta continua de onde parou.
- **Primeira licença de entregador.** Quem termina o primeiro turno (7 de Reputação, com Local, Upper e Return entregues) vira **Certified Courier**. Ela vai abrir Roofline, o próximo bairro. Hoje o jogo diz isso com todas as letras: a rua ainda não existe.
- **O jogo só diz "Progress saved" depois que o servidor de dados confirma.** Se algo falha, avisa e tenta de novo.
- **HUD no celular em pé:** o quadro de contratos não fica mais atrás do botão de segurar, e a seta de direção não cobre mais os botões.
- O que está em mãos **não** é salvo: caixa, posição e fase. Quem sai com uma caixa perde a caixa, não o dinheiro.

## Jogar em 5 minutos
1. Abra a build D no Studio e dê **Play**.
2. Faça o primeiro turno. Ele leva uns 3 minutos. No fim aparecem o recibo, depois **NEW LICENSE** e depois o fim do turno, um de cada vez.
3. Abra o menu (≡): ele mostra a licença, o que falta para a próxima e se o progresso está salvo. No Studio a linha é "Test session: progress is not kept".
4. Para ver tudo em tela de celular: aba **Test → Device**, um iPhone em pé e depois deitado.

Parar o Play apaga a memória. Por isso, no Studio, a prova de "sair e voltar" é a suíte abaixo, em que um jogador sai e volta no mesmo servidor.

## Rodar os testes
Unitários: com o Play ligado, no console do servidor.
```lua
print(require(game.ServerStorage.UnitTestGT005.Run)())
```
Suíte de vários jogadores (um minuto e meio): com o Play parado, na barra de comandos.
```lua
local r = game:GetService("StudioTestService"):ExecuteMultiplayerTestAsync(2, { suite = "GT005" }) print(r.total - r.failed, "/", r.total)
```
As outras são `GT004U`, `GTU01`, `GT002LOOP`, `GT002ART` e `GT001`. `TAPS` confere os toques curtos e usa **um** cliente: `ExecuteMultiplayerTestAsync(1, { suite = "TAPS" })`; com `load = true`, o servidor trava de propósito. Entre uma e outra, espere as janelas da sessão anterior sumirem: se o servidor antigo fecha quando o novo abre, o Studio devolve `nil` e deixa a sessão nova órfã, ocupando memória.

## O que cada aviso quer dizer
| Na tela | Quando | O que o jogador pode fazer |
|---|---|---|
| Finding your courier file | O perfil está chegando | Andar e voar; os contratos abrem quando ele chega |
| Closing your last shift | Outro servidor ainda guarda a sessão anterior | Esperar. Depois de perder o sinal, cerca de um minuto; no pior caso, três |
| (nada) | Tudo salvo | Jogar |
| Not saved yet. Trying again... | A última gravação falhou | Continuar: nada se perde enquanto ele fica |
| Your courier file is out of reach. This visit is not saved; the file is safe. | O perfil não pôde ser lido | Jogar do zero; **nada é gravado por cima do progresso verdadeiro** |
| Your courier file is open in another server. Please rejoin. | O mesmo perfil foi aberto em outro lugar | Entrar de novo; aqui nada mais é pago nem gravado |

## Antes do primeiro teste com dados reais
Nada disto foi feito. Cada item precisa do sim dos criadores.
1. **Publicar a build D no place privado.** É o que liga o Data Store: em um servidor publicado, ele funciona sem nenhuma outra permissão. A opção "Studio Access to API Services" **não** é necessária e deve continuar desligada.
2. O jogo grava em um armazém de teste, `CourierProfiles_Test1`, com uma chave por conta. Ele pode ser apagado sem afetar um lançamento futuro, que usará outro nome.
3. Roteiro: entrar, fazer duas entregas, comprar o Mk II, sair, esperar um minuto e voltar. Depois repetir com dois aparelhos na mesma conta.
4. Quem pedir para apagar seus dados: chave `User_<id da conta>` nesse armazém. O registro guarda só o que está listado acima, sem nome, idade ou conversa.

## Como funciona, em uma página
[`Profile/`](../src/gt002/server/Profile/) tem cinco peças pequenas. `ProfileSchema` diz o que é um perfil válido e converte versões antigas. `ProfileStore` abre, grava e fecha com uma trava por servidor, em uma única operação atômica. `DataStoreBackend` e `MemoryBackend` são as duas gavetas possíveis. `ProfileService` decide quando gravar: na hora em que algo muda, com pelo menos seis segundos entre duas gravações, a cada minuto, ao sair e ao fechar o servidor. O cliente nunca manda valores; ele só recebe. Detalhes em [TECHNICAL_ARCHITECTURE.md](TECHNICAL_ARCHITECTURE.md).
