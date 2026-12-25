# GT-001 — Relatório de QA do Gravity Lab

- **Data:** 2026-12-25
- **Branch / PR:** `feature/gt-001-gravity-lab`
- **Build:** `build/GravityLab.rbxlx`, SHA-256 `742e16f21eda6091bf090949b2e67fc8693d95693d1ce338aa07de79ebf29054`
- **Ambiente:** Roblox Studio 0.751.0.7511605, Windows 11, 16 GB de RAM. Um PC só: servidor e clientes na mesma máquina.
- **Como repetir:** [runbook](../GT-001-RUNBOOK.md#testes)

## Resultado
Os 15 critérios passaram **no Studio**. O criador também jogou e relatou que a inversão gravitacional e a ancoragem funcionaram (2026-12-25). Isso não fecha o gate: não há registro de teste em celular físico, com gamepad ou pela internet.

| ID | Resultado | Evidência |
|---|---|---|
| G01 | PASS | Ciclo real 60/60: viradas em 60,000 s e 120,000 s, uma por `phaseId`, inclusive com rede ruim. Na suíte, 9 viradas em ordem, sem desvio acumulado. |
| G02 | PASS | Terceiro cliente entrou no meio de UP: mesma fase, mesmo fim, contagem correta. Controles abertos em 3,8 s, já com o relógio alinhado, e a primeira âncora foi confirmada pelo servidor. |
| G03 | PASS | Preso por 60 s reais de UP: desvio máximo de 0,27 stud. Pular não solta nem desloca o avatar. Soltar em UP faz subir. Passou depois das correções 3 e 7, abaixo. |
| G04 | PASS | Subida limitada a 26 studs/s e queda a 60 (pico medido: 63,3). Doca superior em ~4,6 s, volta ao chão em ~2,7 s, área inferior em ~2,7 s. Direção no ar: 68 studs/s² em 0,3 s, para 60 configurados. |
| G05 | PASS | Âncora atrás do vidro: `BLOCKED`. Imitação sem tag e âncora distante: `NO_TARGET`. O avatar não se move. Estado, posição e fase adulterados no cliente nunca chegaram ao servidor. |
| G06 | PASS | 2,5 s de aperto contínuo: 14 mudanças de estado (limite 20), nenhuma impossível, nenhum salto de posição. |
| G07 | PASS | Reset em UP e em DOWN: avatar novo no chão, andando, sem âncora. |
| G08 | PASS | Teto da laje, rede, limite superior e queda natural para fora do mapa. Sempre recupera ou deixa manobrar. Ninguém ficou fora dos limites. |
| G09 | PASS | Nenhuma peça fixa se moveu. Caixote solto sobe até a rede (90), o preso para na corda (12) e o fixo não se move. Na rodada 7 o solto escorregou pela borda da rede e subiu por fora (100). Quem sai dos limites volta ao ponto inicial, testado por cima, por baixo e pelo lado. |
| G10 | PASS | Ciclo real: aviso em 10 s, urgente em 5 s, nas duas fases. 117 mudanças de texto com rede ruim, sempre decrescentes, nenhuma negativa ou repetida. |
| G11 | PASS (simulado) | iPhone 7, Galaxy A06 e iPad 9 no simulador do Studio: nada sobreposto ou fora da tela. Prender, soltar e recuperar pelos botões. Teclas E e R no desktop. A câmera girou 0° na virada. **Celular físico: NOT RUN. Gamepad: NOT RUN.** |
| G12 | PASS | Dois clientes com papéis diferentes ao mesmo tempo, com as mesmas viradas do servidor. |
| G13 | PASS | Um cliente saiu preso à âncora. Os outros dois continuaram, sem erros. |
| G14 | PASS | Cinco ciclos: 0 objetos de força e 74 instâncias na arena em todos. Logs sem erro ou aviso. |
| G15 | PASS | Ping de 220 ms, com variação e 8% de perda, por dois minutos: âncora, virada, soltura, voo e recuperação corretos, com os mesmos estados no servidor e no cliente. Maior salto por quadro: 0,45 stud. 36 de 36 apertos aplicados uma única vez. Cliente adulterado volta à posição do servidor. |

**Totais:** testes unitários 33/33. Suíte multi-cliente 46/46, sem nenhum erro no log.

**O que foi medido na build acima:** unitários, suíte completa, ciclo real de 60/60 com rede ruim e retorno do caixote. **Na build anterior, com o mesmo código de jogo:** botões de toque no iPhone 7 simulado e o teste do pulo. **Em builds mais antigas desta branch:** âncora presa pelos 60 s inteiros de UP, layouts do Galaxy A06 e do iPad 9, série de 36 apertos e desempenho. As mudanças posteriores foram as correções 3, 4 e 7, abaixo.

**Desempenho** (um jogador, no Studio): servidor a 16,7 ms por quadro, pior 19,6 ms. Não é medida de celular nem de servidor real.

## Defeitos encontrados e corrigidos
1. **Caixotes não respondiam à gravidade.** As peças carregavam com encaixe Studs/Inlet, e o motor as soldava ao chão. Agora as superfícies são lisas, e um teste falha se surgir qualquer junta.
2. **Botão `BACK TO SAFETY` não respondia.** Ficava sob a lista de jogadores do Roblox. Mudou de canto e acompanha o botão de pulo no toque.
3. **Âncora mostrada e desfeita logo após entrar (P1).** O relógio do cliente começa até 1,4 s atrás do servidor e leva ~2,5 s para alinhar. Nesse intervalo o servidor aplicava os apertos tarde, e o jogador via `Holding on` sem estar preso. Agora os controles só abrem com o relógio alinhado, com a mensagem `Getting ready...` e limite de 8 s. Com 200 ms de ping, abriram em 3,4 s. Em teste à parte, com os controles fechados da mesma forma, as teclas não tiveram efeito.
4. **Fase piscava na virada após um engasgo.** O relógio previsto pode recuar alguns quadros. O HUD usa um relógio que nunca recua.
5. **Postes de âncora no meio das rotas retas.** Foram deslocados e continuam ao alcance do centro das aberturas.
6. **Aviso ilegível sobre as placas e seta pequena.** Aviso ganhou fundo e a seta cresceu.
7. **Pulo dava um tranco no avatar preso.** Rente ao chão, ele saltava até 1,16 stud antes de a âncora o segurar. Agora o pulo fica sem força enquanto o avatar está preso ou se recuperando: 0,13 stud no mesmo teste. No toque, o botão de pulo some nesse período e volta ao soltar.

## Rodadas da suíte multi-cliente
| Rodada | Resultado | O que aconteceu |
|---|---|---|
| 1 | 29/40 | Revelou os defeitos 1 e 5, além de erros da própria suíte. A âncora também se perdeu, provavelmente pelo defeito 3, só identificado na rodada 4 |
| 2 | 38/41 | As três falhas eram da medição da suíte, corrigida depois |
| 3 | 44/44 | Versão anterior às correções 3, 4 e 7 |
| 4 | 37/44 | Revelou os defeitos 3 e 4, com o PC sob carga |
| 5 | 44/45 | Defeitos 3 e 4 resolvidos. Revelou o defeito 7 |
| 6 | 44/46 | Inválida: 1,2 GB de RAM livre. O cliente travou, e o avatar não chegou a se prender |
| 7 | **46/46** | Build final, com a memória livre |

Nas rodadas 5 e 6, um dos clientes registrou 13 erros de scripts internos do Roblox (`CoreGui`, lista de jogadores: `Invalid value for enum CreatorType`). Não vêm do código do projeto e não apareceram nas rodadas 3, 4 e 7.

## Limitações conhecidas
- **P2, toque perdido em travamento.** Se o servidor trava por mais tempo do que o toque dura, o toque se perde. Se quem trava é o cliente, o toque pode chegar tarde e a âncora aparecer por ~0,1 s antes de ser desfeita (visto na rodada 6). Repro: servidor travando 0,35 s a cada 1,37 s, 36 apertos de 50 e 120 ms, 10 perdidos. Nesse teste, cliente e servidor nunca divergiram. Nos dois casos, basta apertar de novo.
- **Transitório ao inverter a direção no ar:** até 3,4 studs/s em um único passo, por causa do Humanoid. Não se acumula.
- **Carga no PC afeta a suíte.** Ela abre até quatro processos do Studio. Com pouca memória ou CPU ocupada, feche outros programas pesados e repita.

## Parâmetros testados
Subida 45 studs/s² até 26 studs/s; queda até 60 studs/s; entrada da força em 0,75 s; ar 20 studs/s e 60 studs/s²; âncora com alcance 12, espera de 0,35 s e ruptura a 18; recuperação de 1,25 s. Todos em `src/shared/GravityConfig.luau`. São hipóteses a ajustar com o playtest.

## O que falta para o gate
1. Criadores analisam o [vídeo v01](../PROGRESS_VIDEO_LOG.md) e dizem se o movimento está agradável.
2. Celular físico: alcance do polegar, leitura e FPS.
3. Gravação com dois clientes. O vídeo v01 mostra um cliente só.
4. Revisão e merge do PR.

**Estado:** IN_PROGRESS, implementado e testado no Studio, aguardando playtest e revisão.


## Revisão de evidência posterior (ChatGPT, 2026-12-25)
Vídeo v01 revisado: [análise completa](../GT-001-VIDEO-REVIEW.md). Núcleo visual aprovado; teste manual inicial do criador positivo; o vídeo é de um cliente conduzido por script segundo log. Não substitui G01–G15 nem comprova R, dois clientes, celular físico ou internet. Resultados originais preservados; gate ainda depende das pendências acima. Próxima ação: preflight GT-002 com os testes restantes e revisão/integração autorizada do PR #2.
