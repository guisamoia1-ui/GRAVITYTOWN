# Multiplayer, combate, territórios e eventos

> **D-PLAY-02 (30/12):** primeira variante adicional de evento é [Gravity Convergence](GT-B02-EXPERIENCE-EVOLUTION.md), objetivos de regular contrapeso, movimento/UP/DOWN/coop, preserva OperationRules e capítulo existente. Opt-in, neutral ground, no player combat, no kills, no paid score; hipótese local, não implementação. PvP segue pós-gate.

## Princípio
A gravidade é evento coletivo, não uma experiência de cada jogador isolada. Mesmo servidor para ambos lados no slice, relógio e regras compartilhadas. Jogar sozinho continua viável. Multiplayer adiciona ajuda, competição e histórias, não necessidade de sofrer griefing. Meta inicial: dois clientes testados; cap real do servidor definido por teste de desempenho.

## Territórios
SAFE (spawns, mercados, centrais): sem PvP, ataques/impulsos de adversário não afetam outro, sem chance de roubar carga.
RISK_PVE: NPCs, ambiente, caixas, desafio; sem PvP involuntário.
CONTESTED: entrada explicitamente comunicada, opt-in a contrato/evento, regras conhecidas, saída e proteção de spawn. Server valida flags, time, objetivo e cooldown. Sem dano/controle se alvo protegido, aliado, fora da zona ou sem consentimento/estado válido. Não usar itens pagos como vantagem na modalidade competitiva.

## Combate e interação
Estilizado, focado em posicionamento e transporte. Ferramentas futuras: pulse de empurrão limitado, breves efeitos de controle, bloqueio ou escudo de carga, tração. Nunca ataques que mantenham jogador preso indefinidamente; cooldown, imunidade temporária após controle, cap de knockback, remoção de efeitos ao sair zona/reset. Prioridade de feedback e desescalada; sem gore. Parede, hook, colisão e rede não devem virar exploit de lançamento. Equipamentos competitivos normalizados. Não roubar itens permanentes/Robux; perder bônus/objetivo de evento apenas. Jogadores podem relatar abuso/usam proteções da plataforma; não criar chat privado externo.

## Atividades planejadas
- Rescue: ajudar caixa de outro jogador por interação autorizada; propriedade original preservada, recompensa justa.
- Heavy cargo: party de 2+ assume papéis, permissões server e cancelamento/abandono seguro.
- Convoy: escolta NPC (UP), interceptação NPC (DOWN). Evento compartilhado PvP apenas consensual.
- Gravity Wars: período anunciado em região, duas facções recebem objetivo. Pontos por progressão do objetivo, não por farming de mortes. Se uma facção tem poucos jogadores, ajustar tamanho de partida/rotas ou mover para NPCs; não inflar recompensa por lado artificialmente sem medir. Vitória recompensa participantes por contribuição validada e pode ajustar bandeira/contratos temporariamente; não bloquear derrota permanente.
- Corrida: percurso, checkpoints ordenados, tempo servidor, normalização; não pagar leaderboard por exploit.
- Guildas/empresa/gangue: nome moderado, identidade, sede e contratos coletivos; pós-MVP. Sem dependência para progressão.

## Sync e segurança
Compartilhar snapshot de fase, contrato e presença, não replicar segredo/dados desnecessários; server autoritativo para resultados. Limitar chamadas, validar alvo/distância/tempo e rate. Controlar network ownership/forças com limites, idempotência de eventos. Late join, rejoin, morte, leave do carrier/host, mudança de fase, conflito de dois pedidos simultâneos. Sem confiança em client para recompensas ou leaderboard.

## Aceite slice
Dois usuários em lados diferentes completam rotas simultâneas; ambos observam mesma inversão; sem interferência fora de atividade autorizada; reset/leave de um não quebra outro; zona compartilhada acessível e legível. PvP completo/Gravity Wars após validação do loop comum e segurança.
