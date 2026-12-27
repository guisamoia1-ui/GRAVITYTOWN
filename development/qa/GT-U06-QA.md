# GT-U06 — QA da build K (Uptown funcionalmente completa, candidata local)

**Estado:** em execução. Nada desta etapa foi publicado. **O U-GATE não está aprovado:** só os criadores podem aprová-lo.
**Especificação:** [prompt](../../prompts/GT-U06-BUILD-K-FUNCTIONAL-COMPLETION.md) · [progressão e equipamentos](../../systems/GT-U06-PROGRESSION-AND-EQUIPMENT.md) · [brief REF-K01](../../references/REF-K01-EQUIPMENT-BRIEF.md)

## K0. Linha de base: a build J, antes de qualquer mudança
**Data:** 2026-12-27 · **Arquivo:** `GravityTown-GTU05-preview.rbxlx`, SHA-256 `d13ff1581d6b5892c8f4962eaf8c9966a55e665a53d58206475d568322c66ed5`, conferido antes dos testes · **Ambiente:** Windows 11, Roblox Studio, RTX 3060, 16 GB, sessões de vários clientes no mesmo computador.

| Verificação | Resultado hoje | Repetida agora? |
|---|---|---|
| Unitários | 165 de 165 (33 + 23 + 16 + 24 + 41 + 28) | sim |
| `GT001` · `GT002LOOP` · `GT002ART` | 46 de 46 · 52 de 52 · 29 de 29 | sim |
| `GT004U` · `GT005` · `GTU01` · `TAPS` | 37 de 37 · 35 de 35 · 26 de 26 · 8 de 8 | sim |
| `CROWD` | 9 de 9 | sim |
| `WARD` Roofline · White Stairs · Bonded Stores · Glasshouse Terraces | 32 de 32 · 68 de 68 · 41 de 41 · 44 de 44 | sim, um bairro por distrito |
| `WARD` dos outros 11 bairros e `TOUR` | 460 de 460 · 47 de 47 | **não**: resultado da [build J](GT-U05-QA.md), no mesmo arquivo e no mesmo dia. Repetidos depois sobre a build K |

A soma das integrações do GT-U05 confere: 645 + 47 + 9 + 233 = 934.

**Dados e dinheiro na J.** Conferido por `GT005` (clientes reais, armazenamento em memória) e pelos unitários de perfil:
- falha de gravação, nova tentativa e aviso honesto ao jogador (`RETRYING`, `GUEST`, `LOST`);
- saída logo depois de um pagamento: o dinheiro fica gravado e a trava é liberada;
- outro servidor assume o perfil: quem perdeu a trava não ganha mais nada e não sobrescreve;
- perfil danificado ou de versão futura: não é tocado, e a pessoa joga como visitante;
- contrato pago uma vez e compra feita uma vez, mesmo com pedidos repetidos.

Nenhum P0 ou P1 local novo. **NOT RUN:** Data Store real, internet entre máquinas, celular físico, jogador novo.
