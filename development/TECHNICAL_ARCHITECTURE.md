# Arquitetura técnica proposta — Roblox/Luau

Não é uma arquitetura implementada; validar ferramentas, APIs atuais e Studio durante GT-001. Proteger as decisões de design, não impor detalhes que não foram testados.

## Fluxo de código
Se houver sync disponível (ex.: Rojo), preferir arquivos Luau versionados e place/config reproduzível. Não introduzir dependências sem necessidade. Caso não haja sync, fornecer scripts e passos explícitos por serviço do Roblox Studio, hierarquia, instalação, rollback e testes; não dizer que publicou ou abriu Studio se não o fez. Quando usar APIs específicas, verificar documentação oficial atual.

Estrutura lógica (nomes orientativos, ajustar ao projeto confirmado):
- Shared/config: GravityConfig, ItemCatalog, ContractCatalog, FactionConfig, schemas, constantes, tipos/string keys. Uma fonte de verdade para tuning.
- Server/services: GravityService (ciclo, snapshot), CharacterTraversalService (estado, validação, recuperação), AnchorService (alvo), ContractService (estado/payout), ProfileService (persistência posterior), EconomyService (transações), FactionService (permissões/ranks), ZoneService (segurança), EventService (futuro).
- Client/controllers: GravityController (HUD/reconciliação, efeitos), InputController (desktop/mobile), TraversalController (controle responsivo compatível com server), ContractController (UI), Audio/Camera (feedback, acessibilidade). Cliente não grava estado do jogo autoritativo.
- World: distrito/rota definidos por IDs estáveis, spawn/checkpoint, alvos de âncora e entrega marcados; pastas/coleções sem depender de nomes de objetos decorativos; config para limites.
- Server entrypoint inicializa serviços em ordem pequena, sem require circular; uma conexão por responsabilidade, cleanup idempotente.
- Tests: validação de funções puras, fixtures de config, casos de integração e manual em Studio. README de rodar/testar, sem segredos.

## Separação de responsabilidades e contratos de rede
| Pedido | Entrada cliente | Verificação servidor | Saída |
|---|---|---|---|
| anchor/release | targetId e intenção | personagem válido, proximidade, LOS, estado, alvo tagueado, rate e cooldown | estado autorizado/rejeição |
| hook | alvo/direção dentro do contrato | range/LOS/cap/cooldown, alvo válido e estado | tether state |
| contract accept/pickup/drop/deliver | contractId/targetId | elegibilidade, localização, ownership, estado, prazo, qualidade, nonce | resultado e snapshot |
| purchase/equip | itemId/revision | catálogo, saldo, rank, regra da facção, slots, idempotência | entitlement/equip snapshot |
| faction select | factionId | só escolha válida e estado autorizado | spawn/faction snapshot |

Nunca aceitar payout, progressão, posição, fase, dano ou saldo declarados pelo cliente como verdade; IDs e argumentos limitados, rate limits, replays tratados, ownership e prioridade. Evitar RemoteEvent geral com comandos arbitrários. Mensagens não usar segredos. Teste de requests inválidos e duplicados. Cliente pode prever visual e reconciliar correções, mas não pode outorgar prêmios.

## Física, relógio e desempenho
Uma fase global por servidor; timestamp base monotônico/adequado sincronizado, previne drift, eventos em fronteiras uma vez por ID; late join usa snapshot. Implementação deve preservar mundo fixo/objetos seletivos, massa e cap; verificar forças duplicadas, network ownership e tradeoff de responsividade. Câmera sem flip brusco. Limites de recuperação para sair de qualquer zona. Remover forças/conexões nos lifecycle hooks, não criar loops por frame independentes para cada NPC/prop, agrupar operações e reciclar assets quando mensurado.
Budget provisório: priorizar mobile com meta inicial 30 FPS estável em dispositivo de referência escolhido; medir frame time, memória, CPU server, replicação e picos durante inversão. Não inventar números se não mediu. Game final poderá usar streaming/segmentação; testar acesso a partes que ainda não replicaram, checkpoint, carregamento e fallback; não perseguir arquitetura de escala sem evidência.

## Dados e transações
GT-001: estado de sessão só; não persistir. GT-002: economia local de sessão server-side e adapter de persistência, sem fingir que dados sobrevivem se ainda não implementados. Gate de persistência antes de expansão/compras reais. Esquema versionado proposto: schemaVersion, profileId/userId (server), faction, Credits, Rep por lado, Parts, inventory/entitlements, equipped, licenses, storyFlags, lastCheckpoint, completion keys/journal. Não armazenar secrets, chat, GPS ou dados pessoais. Save com retries/backoff, concorrência/sessão, migration, falha segura, idempotência e observabilidade; não sobrescrever dados se load falhou. Testar desconexão durante entrega/transação, rejoin, retries. Não usar DataStore de produção em testes sem autorização.
Economia usa uma operação de transição e recompensa persistível/reconciliável com ID único; replay não paga de novo. Não prometer transação atômica distribuída sem mecanismo validado. Receipts/entitlements quando monetização autorizada, sem confiar em cliente.

## Qualidade código
Funções puras onde possível, tipos claros, nomes ingleses, parâmetros config, sem duplicação de lógica, logs de contexto (sem spamming), erros tratáveis. UI separada de gameplay. Assets versionados/tagueados com provenance. Nenhum placeholder deve se tornar produção silenciosamente. Checar lifecycle/desconexão, tempo e concorrência antes de afirmar pronto.

## Aceite técnico
Reproduzir instalação em clone limpo/Studio reconstruído, sem erros de runtime inesperados. Deixar comandos/runbook, versão da ferramenta e evidência real. Se ferramenta ausente, fornecer passos para usuário e marcar IMPLEMENTED_UNVERIFIED. Segurança, limites e testes obrigatórios são parte da tarefa, não polimento.

## Implementado no GT-001
Correspondência entre esta proposta e o código. A árvore completa está no [runbook](GT-001-RUNBOOK.md#árvore-de-serviços).

| Proposta | Código | Observação |
|---|---|---|
| GravityConfig, strings | `src/shared/GravityConfig.luau`, `Strings.luau` | Única fonte de tuning e de textos |
| GravityService | `src/server/GravityService.luau`, `src/shared/GravityClock.luau` | Só ele escreve o snapshot |
| CharacterTraversalService, AnchorService | `src/shared/Simulation/`, `src/shared/AnchorRules.luau` | Mesmo código no servidor e no cliente. O resultado do servidor vale |
| GravityController, InputController | `src/client/HudController.luau`, `src/shared/Simulation/PlayerInput.luau` | A interface só lê estado |
| Sincronização de entrada | `src/client/SyncGate.luau` | Abre os controles quando o relógio alinha |
| Toque curto (GT-005) | `src/client/PressLatch.luau` | Mantém o sinal `…Latch` do botão até o servidor confirmar que viu o toque, no máximo 0,6 s. A simulação soma os dois sinais; o cliente continua mandando só estado de botão |
| World por tags e IDs | `src/shared/WorldRegistry.luau` | Tags e atributo `Id`, nunca nomes decorativos |

### Camada de arte do GT-002
| Parte | Código | Observação |
|---|---|---|
| Conversão dos GLBs | `tools/build-art.ps1`, `tools/art/GltfArt.cs` | Lê os originais e gera `build/art/`, que não é versionado |
| Escolha e posição | `src/gt002/art/catalog.json`, `districts/*.json` | Recortes, materiais, colisores simples, balcões e placas; um arquivo por distrito |
| Montagem no cliente | `src/gt002/client/UptownArt.luau` | Marcadores `UptownArtOrigin`; só decoração, sem colisão nem raycast |
| Placas | `src/gt002/client/GravityBoards.luau` | Mesmo snapshot e mesmo arredondamento do HUD |
| Peças no avatar | `src/gt002/server/CargoArt.luau` | Sem massa; mostra o estado, não decide |
| Kit de cidade | `tools/art/CityKit.cs`, `OldUptown.cs` | Fachadas, piso e skyline originais, gerados na construção |
| Câmera | `src/gt002/client/CameraWalls.luau` | Para antes das construções, por cálculo próprio, sem raycast |

### Entregas do GT-002.B
| Proposta | Código | Observação |
|---|---|---|
| ContractCatalog, ItemCatalog | `src/gt002/shared/DeliveryConfig.luau` | Única fonte de contratos, balcões, preços e limites |
| ContractService | `src/gt002/server/CourierService.luau`, `shared/ContractRules.luau` | Um contrato por jogador. Regras puras, testadas à parte |
| EconomyService | `src/gt002/server/Ledger.luau` | Salvo desde o GT-005. Cada contrato paga uma vez |
| ProfileService | `src/gt002/server/Profile/` | Desde o GT-005; ver abaixo |
| ContractController | `src/gt002/client/Courier.luau`, `CourierHud.luau`, `ContractBoard.luau`, `Waypoint.luau` | Mostra o que o servidor publicou |

**Pedido do cliente:** uma ação (`ACCEPT`, `PICK_UP`, `DELIVER`, `CANCEL`, `BUY`) e um ID. O servidor lê sozinho posição, posse, saldo e pagamento, e responde a no máximo 10 pedidos seguidos e 5 por segundo.

**Mk II:** o servidor grava `GT_AirControl` no avatar, e a simulação do GT-001 lê esse número, limitado a 1,5. Escrever o atributo no cliente não muda o servidor.

**Novo distrito:** um JSON em `districts/`, com seus balcões, e as entradas em `DeliveryConfig`. Nenhum serviço conhece bairro pelo nome.

Contrato de rede: a linha *anchor/release* da tabela acima previa um `targetId` enviado pelo cliente. Na implementação o cliente envia só o estado do botão, e o servidor escolhe a âncora válida mais próxima.

### Progresso salvo do GT-005
| Parte | Código | O que decide |
|---|---|---|
| Forma e versão do perfil | `src/gt002/server/Profile/ProfileSchema.luau` | O que é válido, limites, migração. Ler nunca conserta: perfil quebrado ou de versão futura é recusado como está |
| Abrir, gravar, fechar | `Profile/ProfileStore.luau` | Trava por servidor dentro do mesmo `UpdateAsync` que lê e grava; tentativas com espera crescente |
| Gavetas | `Profile/DataStoreBackend.luau`, `Profile/MemoryBackend.luau` | Data Store em servidor publicado; memória no Studio, e o jogo diz isso |
| Quando gravar | `Profile/ProfileService.luau` | Na hora da mudança, com pelo menos 6 s entre duas gravações; a cada 60 s; ao sair; ao fechar o servidor |
| Dinheiro, licenças | `src/gt002/server/Ledger.luau`, `shared/Licenses.luau` | Regras puras. A licença sai da contagem de entregas do servidor |
| Bairros | `src/gt002/shared/CityMap.luau` | 16 IDs estáveis, com estado e licença. Nenhum serviço cria geometria a partir dele |

**Uma chave por conta**, `User_<id>`, com `schema`, `revision`, `savedAt`, `session` (a trava) e `data`. O perfil tem Credits, Reputação por facção, Mk II, licenças, contagem de entregas, os últimos recibos e o ponto do primeiro turno. Não tem posição, fase, caixa em mãos, nome nem conversa.

**Falhas:** sem leitura não há gravação. Quem entra sem perfil joga como convidado e nada dele toca a chave. Se outro servidor assumiu a trava, este para de pagar e avisa. Um resultado incerto é resolvido lendo de novo a marca da própria gravação.

**Limite conhecido:** pagamento e gravação não são uma operação só. Se o servidor cair nos segundos entre um pagamento e a gravação, esse pagamento se perde. Nunca paga duas vezes.
