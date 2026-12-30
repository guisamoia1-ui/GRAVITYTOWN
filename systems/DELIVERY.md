# Delivery & contracts

> **D-ART-04 — [LIVING CITY / circulação monumental](../world/GT-B02-LIVING-CITY-ROUTES.md)**: nova direção do criador complementa D-ART-03, sem substituir o escopo de reconstrução dos 5 distritos. Vias grandes exploráveis, multidões NPC em circulação adaptada à inversão e fragilidade da carga como desafio de rota/pouso. Reutilize regras/arte e siga os gates; não presumir implementação. Leia antes de executar.

**Loop central:** escolher → retirar → proteger/transportar → navegar → entregar/recuperar → recompensa → novo contrato. Nenhum prêmio apenas por entrar em zona sem contrato válido.

## Esquema lógico proposto
ContractDefinition: templateId, faction, minLicense, startDistrict/pickupId, destinationId, type, suggestedPhase, tier, weightClass, baseReward, expectedTime, durationOptional, conditionRules, risk, prerequisites, partyLimit. Instância no servidor: contractId único, player/partyId, status, issuedAt, acceptedAt, pickupAt, expiresAt (se houver), cargoId, cargoQuality, currentCarrier/owner, deliveryNonce/consumed, result. Client recebe snapshot estritamente necessário; servidor valida IDs, identidade, estado e distância.

## Máquina de estados
OFFERED → ACCEPTED → PICKED_UP → IN_TRANSIT → DELIVERED (terminal). Alternativas: LOST → RECOVERED/FAILED; CANCELLED; EXPIRED. Estados terminais não pagam novamente; transições específicas e idempotentes. Só uma ativa no MVP; iniciar outra pede cancelamento explícito. Cargo não surge em duplicidade no respawn/rejoin.

- ACCEPT: verificar licença, origem, disponibilidade, cooldown, capacidade, propriedade. Não enviar valor de prêmio calculado pelo cliente.
- PICKUP: validar posição e contrato. Anexar visual da caixa à mochila/mãos com ID lógico; estoque/dummy regenerado sem duplicações.
- TRANSPORT: no protótipo caixa fica protegida e estável enquanto carregada; durante falha/soltar pode ficar recuperável em ponto garantidamente alcançável. Carga física visual não é fonte financeira. Depois adicionar perda de qualidade por impactos validados, peso, proteção e assistência.
- DELIVERY: validar destino, distância, dono/party, cargo presente, prazo/estado; consumir atomicamente status e aplicar recompensa uma vez. Dar feedback de base, bônus qualificação e ganhos de reputação. Se requisição duplicada, retornar resultado anterior, sem pagar de novo. Persistência posterior com journal/transaction idempotente; não prometer atomicidade entre serviços sem prova.
- FAIL: perder bônus/tempo e retornar/reativar rota; não punir com perda arbitrária de equipamento. Off-map: recuperar, checkpoint ou reemitir contrato; sem soft-lock.
- DISCONNECT: no protótipo cancelar contrato de sessão e limpar visual; documentar. Em produção, persistir ou fechar de modo consistente; recompensas comprometidas não podem desaparecer ou duplicar.

## Catálogo planejado
| Tipo | Gameplay | Recompensa/risco |
|---|---|---|
| Standard | pickup e entrega básica | base |
| Express | prazo pela rota | bônus se dentro |
| Fragile | evitar impactos/controle | qualidade |
| Heavy | potência/capacidade/co-op | maior, não bônus injusto |
| Secret | rota alternativa, NPC específico | risco/descoberta |
| Rescue | recuperar carga solta | salvar missão |
| Convoy Defense | transportar/escort NPC | coop |
| Interception | alvo NPC, PvP só aceito | maior risco |
| Legendary | etapas e história | milestones |

Missões iniciais planejadas: UP-T01 entrega loja→central, UP-T02 Roof 7, UP-T03 expressa/frágil de retorno; DOWN-T01 Scrapmarket→oficina, DOWN-T02 queda controlada a estação, DOWN-T03 recuperar carga clandestina; IDs e destinos finais dependem de blockout. Mesma densidade de rotas e remuneração alvo, não mesmos visuais e diálogos.

## UX
Um contrato ativo, destino destacado, carga/status/tempo se expressa; direção por ícone e placa do mundo, sem poluição. Mensagem clara de falha e alternativa. Informar risco PvP antes da aceitação, não surpreender jogador em contrato comum. Recompensas legíveis sem inventar drops aleatórios pagos.

## Critérios GT-002
Primeiro contrato completa e recompensa uma vez; tentativa sem cargo ou distância inválida rejeitada; duas requisições simultâneas não pagam duas vezes; reset/desconexão limpa; contrato pode ser cancelado; checkpoint não quebra missão. Uma entrega vertical exige uso deliberado de UP, outra/retorno usa DOWN. Controles funcionam com mobile. Testes documentados.
