# Equipamentos e builds

Equipamentos são extensão da habilidade gravitacional, não somente números. Slots e stats limitados. Defaults e caps configuráveis; nenhum preço/limite final até playtest.

| Item | Função | Atributos | Contrapartida/limite |
|---|---|---|---|
| Gravity Core | Ajusta aceleração/velocidade efetiva pessoal | lift, cap, control | maior velocidade exige frenagem e distância, não muda fase |
| Gravity Boots / Anchor | Permanecer preso a superfície autorizada | range, hold, cooldown | precisa ponto válido, soltar para navegar |
| Grappling Hook | Agarrar e puxar a alvo | range, retractSpeed, cooldown | validação de LOS, alvo, teto de velocidade |
| Gravity Controller | Manobra durante voo | lateralControl, brake | caps e cooldown |
| Cargo Pack | Transporte seguro | slots, maxWeight | carga reduz manobra via regra de jogo, não física real |
| Cargo Shield | Proteção de frágeis | protection | não invulnerável |
| Parachute | Descenso controlado | drag, deployTime | uso limitado por fase/condições; fallback de início grátis |

## Princípios de upgrade
- Progressão inicial: melhoria fácil que muda a sensação (alcance/controle, não apenas dinheiro por clique). Introduzir um atributo por etapa.
- Potência maior pode ultrapassar destino; controle, âncora e compreensão do timing ainda necessários.
- Variante de facção com silhueta e tradeoff; mesma banda de desempenho. Nenhum item essencial bloqueado por pagamento. Equipamento pago pode adiantar progresso PvE, mas não superar teto do competitivo.
- Aparência retro industrial: ferragens, cobre, tecido, sinais; Downtown modificado com peças de sucata. Aumentos visualmente reconhecíveis, sem destruir escala do avatar.
- Craft com Gravity Parts pós-slice. No MVP compra um upgrade em Credits, validação de nível, custo e saldo server; repetir request não cobra duas vezes. Catálogo único versionado: itemId, kind, tier, statModifiers, cost, requiredRank, allowedModes, factionVariant, unlocked. Não hardcode em UI.
- Não deletar equipamento ao falhar contrato. Testar equipar, desequipar, respawn, reconnect, requests inválidos e buffs cumulativos/cap.

## Build inicial
GT-001: âncora básica (gancho dummy/simples só se pré-requisito), força regulável, sem loja. GT-002: gancho de navegação e caixa, primeira melhoria de controle/alcance. GT-003: variantes e reputação. Depois expandir, nunca criar catálogo inteiro antes de movimentação.


## Build K — primeira extensão
[Especificação executável](GT-U06-PROGRESSION-AND-EQUIPMENT.md) e [prancha original REF-K01](../references/boards/REF-K01-uptown-equipment.png) com [brief por painel](../references/REF-K01-EQUIPMENT-BRIEF.md). MK2 + cinco itens funcionais via Credits opcionais; não antecipar o restante do catálogo, Robux ou combate.
