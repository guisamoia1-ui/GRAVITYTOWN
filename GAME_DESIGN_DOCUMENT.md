# GRAVITYTOWN — Game Design Document v0.1

> **D-RESET-01 — prioridade vigente: Gravity First / reconstrução integral (30/12/2026).** [Despacho noturno GT-RESET-01](prompts/GT-RESET-01-GRAVITY-FIRST-FULL-ISLAND.md) | [Party/Gravity Index](systems/GT-DPLAY11-PARTY-READINESS.md) | [Identidades regionais](world/GT-RESET01-ISLAND-IDENTITY.md). O criador + ChatGPT orientam decisões de produto; Claude executa, corrige e escolhe soluções técnicas dentro do contrato, não muda a visão sem aprovação. Nova identidade RPG de aventura gravitacional (D-PLAY-04–10), não delivery-first/facção obrigatória. Primeira ilha Gravity Town inteira reconstruída, não fatia; prioridade A macro integral → B tutorial/Instituto → C party/prontidão → D QA e candidata. Tarefas futuras ficam em design. A autorização local só se inicia com despacho do criador; sem microaprovações durante a fila, sem publicar/merge main/settings/gastos/dados reais. Preservar baseline e evidências; não apagar histórico. Esta decisão prevalece sobre filas, escopos e direção antigos conflitantes abaixo; critérios de segurança, direitos e QA proporcional D-FAST-02 seguem vigentes. 

> **D-PLAY-02 — direção de experiência noturna (30/12/2026):** novo feedback do criador: ampliar além de entregas; gancho universal em superfícies aptas, tempo/mini-mapa claros, prólogo de provas e afinidade antes da facção, revelação da Downtown em queda original, rivalidade por objetivos. [Especificação de produto](systems/GT-B02-EXPERIENCE-EVOLUTION.md) · [BIG PROMPT T2.A-X](prompts/GT-B02-T2AX-NIGHT-WORLD-EXPERIENCE.md). **A prioridade artística D-ART-02 continua;** executar A→B→C→D localmente sem aprovações intermediárias, uma candidata saudável, QA proporcional e evidência antes/depois. T2.B/T2.C e T3 continuam aguardando revisão humana. A transferência por Robux é hipótese comercial, não ativar compras; escolha inicial gratuita e consciente, sem punição por skill. Não publicar, mudar settings, gastar, DataStore real ou merge main.

**Status:** baseline criativa; implementações e parâmetros a validar. Plataforma Roblox, multiplayer, controle mobile/desktop; público amplo; interface inicial em inglês localizável. O título comercial é provisório. UPtown e Downtown são duas partes do mesmo universo.

**Sequência de produção aprovada (26/12/2026):** UPtown First. Produzir e validar primeiro a metrópole superior completa no escopo acordado, depois Downtown. [Masterplan](world/UPTOWN_MASTERPLAN.md) tem cinco distritos, referências, milestones e gate U. Seção abaixo descreve o jogo FINAL; no dev/playtest superior, a entrada é provisoriamente UPtown, sem seleção falsa de facção ou Downtown incompleto. Preparar sistemas extensíveis, sem implementar o lado inferior antes do gate.

## 1. Pitch
Em uma civilização vertical, todo dia a gravidade muda por um minuto. Quem domina esse fenômeno controla as rotas de entrega. Escolha a ordem de UPtown ou a rebelião de Downtown; prenda-se, solte-se, pilote a trajetória, transporte cargas, evolua equipamentos, descubra distritos e dispute contratos. **Gravity doesn't pick a side. You do.**

## 2. Pilares, anti-pilares e critérios
| Pilar | Tradução em gameplay | Sinal de sucesso |
|---|---|---|
| Gravity Mastery | ciclo previsível, impulso, âncoras, controle e aterrissagem | jogador escolhe deliberadamente soltar/segurar |
| Delivery | encomendas com destinos, riscos, rotas, clientes e prêmios | entrega muda decisões de movimentação, não só seta |
| Progression | equipamentos, licenças, reputação, desbloqueio vertical | diferença de habilidade e acesso visível |
| Faction Conflict | duas culturas e contratos assimétricos, fronteira | rivalidade voluntária e retornos equivalentes |
| Discovery | cidades acima/abaixo, mistérios e capítulos/VHS | jogador vê metas no horizonte e quer explorá-las |

Anti-pilares: clicker/AFK como loop principal; labirinto de UIs e moedas; PvP griefing; combate genérico substituindo as entregas; física imprevisível; P2W que domina competição; escalada infinita que ignora destinos; expansão antes de validar qualidade; cópia de anime ou jogo.

## 3. Jornada
- Entrada: panorama dos lados, escolha clara da facção (explica estilos, sem obrigar escolha de gênero/moral pessoal); jogador usa próprio avatar. Protagonista dos filmes pode aparecer como NPC recorrente. Primeira sessão apresenta 1 contrato, não dez telas.
- Primeiro contato: cidade viva, relógio e sinos, NPC demonstra prender-se, seta visual integrada, âncora próxima; faça a primeira entrega terrestre curta e depois uma vertical. Não obrigar ficar parado esperando fase; há entregas, posicionamento, exploração, treinamento.
- Loop curto 1–3 min: pegar contrato → escolher rota e fixar carga → agir conforme a fase → adaptar a trajetória/âncora → entregar/recuperar → recompensa clara → aceitar próxima rota.
- Loop médio 10–30 min: combinar rotas, equipar melhorias, reputação, descobrir checkpoint/distinto cliente; contratos especiais de carga frágil, pesada, expressa.
- Loop longo: licença, novos distritos, build de equipamentos, operações cooperativas, facções, rotas secretas, capítulos.
- Falhas devem ser recuperáveis. Perde-se oportunidade/bônus/tempo, nunca progresso permanente ou equipamento pago. Sem compra obrigatória de revive. Reset voluntário antes de soft-lock.

## 4. Geometria e sistema gravitacional
Uma cidade vertical contínua com ponto zero na fronteira, altitudes positivas UPtown e negativas Downtown. UP move soltos para cima; DOWN para baixo; não há necessidade de voar infinitamente. Mundo estrutural fixo e objetos marcados interativos; redes limitam trajetória, portas de lançamento criam rotas, plataformas seguras/âncoras pausam movimento. No retorno, é preciso controlar trajetória, não colidir obrigatoriamente. Equipar gancho, botas e controle modifica a interação pessoal, não o relógio mundial. Ver GRAVITY e DISTRICTS.

## 5. Fações e história
Skyward Union (nome provisório) é a organização de entregas oficial que protege leis e rotas; Undertow Syndicate opera clandestinamente, enfrenta patrulhas, sabota operações e recupera materiais. Membros do sindicato têm contratos de vilania, porém residentes comuns não são vilões por origem. As facções coexistem no servidor; iniciante seguro; competição em região declarada e opt-in. Mesma taxa esperada de progressão, estilos alternativos. Reputação é específica do lado; novos contratos revelam capítulos em perspectivas diferentes.

## 6. Contratos e mundo vivo
A central gera oportunidades conforme licença, fase e distrito. Identificador de contrato único, dono/party, pickup, destino, tipo, risco, duração, qualidade, recompensa; server valida. No primeiro build, contrato padrão por facção e depois expressa/frágil. Longo prazo: padrão, expressa, frágil, pesada, secreta, resgate, escolta, interceptação NPC/PvP consensual, lendária multi-etapas. NPCs e clientes originais; não toda caixa é a mesma cor. Recompensa por distância/risco/estado/tempo, não apenas quantidade.

## 7. Progressão e builds
Credits compra melhorias; Reputation libera novos contratos/licenças; Gravity Parts permite fabricação. A progressão é por marcos de domínio, licenças e acesso, não ganho bruto infinito. Reputação não diminui simplesmente por cair; contratos fracassados não rendem prêmio. Equipamentos: Gravity Core, Boots/Anchor, Grappling Hook, Controller, Cargo Pack, Cargo Shield, Parachute. Stats configuráveis e limitadas: velocidade, aceleração, alcance, recuperação, controle, capacidade, proteção. Equipamentos podem ter tradeoffs, jamais impossibilidade de jogar sem Robux. Introduzir poucos stats por vez. Rank final é título e acesso, não vitória automática.

## 8. Social e combate
Servidores com ambas as facções e rotas compartilhadas. Hubs seguros; PvE em zonas de risco; PvP em zonas opt-in com regras e saídas. Comboios, resgates, carga cooperativa, corridas e Gravity Wars posteriores; resultado transitório e cosmético/econômico moderado, não bloqueia facção derrotada. Combate estilizado por posicionamento, pulso, controle, defesa, desaceleração/âncoras e carga; nenhuma gore; não ataques em spawn. Grupos/guildas de entregadores e empresas no pós-MVP. PvP não rouba inventário permanente.

## 9. Economia e monetização
Economia testada por tempo de sessão, ganhos medianos, custo de upgrades e equilíbrio entre lados. Ganhos e compras server-side. Cosméticos, conveniência, vantagem moderada de progressão: exemplo +25% Credits PvE ou uma capacidade adicional com contrapartida. Não fixar preços Robux nem ativar compra antes de validar; evitar paid RNG, pressão, hardware gated e vantagem dominante em PvP. Referência ECONOMY_MONETIZATION.

## 10. Experiência e direção
Old Uptown traz tijolos, madeira, verde/cobre, relógios, placas, comércio, redes, luz quente. Downtown usa ferro recuperado, iluminação âmbar, arquitetura estratificada, tons frios/vermelho moderado e complexidade industrial. Legibilidade do gameplay sempre visível. NPCs reagem a sinos, caixas flutuam se soltas, ruas se adaptam. Nenhuma estética genérica de simulator com painéis brilhantes espalhados. UI mínima: fase/tempo, contrato e estado da carga, interação contextual, moedas/reputação quando necessárias. Mobile-first, câmera não vira 180°; configurações de movimento reduzido, contraste e feedback visual além de som.

## 11. Metas de protótipo (hipóteses)
- Primeiro contato e ação em até 60s, primeira entrega tutorial ~2–4 min, primeiro upgrade 5–10 min se a economia real justificar.
- Provar que o loop é compreendido sem texto longo e divertido com pelo menos rotas UP/DOWN.
- Sem duplicação, soft-lock ou perda de dados; jogadores conectados em qualquer fase recebem estado correto.
- Teste inicial com dois clientes e dispositivos sustentáveis; perf medido, metas não garantias. Não declarar métricas de retenção sem usuários.
- Revisar: conclusão de primeira entrega, tempo de primeira recompensa, frequência de falhas e recuperação, duração do ciclo, frustração/dominância de uma facção, conforto de câmera, latência.

## 12. Escopo
Vertical slice (não jogo final): sandbox e depois dois minidistritos, uma plataforma alta/baixa, fronteira, 3 contratos simples por facção, núcleo gravitacional, âncora/gancho, carga, dinheiro/reputação/upgrades básicos, UI e dois clientes. Fora: mundos completos, mercado global, clãs, PvP ranqueado, eventos globais, monetização real, dezenas de assets. Roadmap governa expansão.

## 13. Critério de identidade
Se uma feature não fortalece pelo menos um pilar e não se integra ao mundo, não merece prioridade. Cada melhoria deve registrar qual problema resolve e como será medida.


## 14. Direção permanente de mapa (D-056)
Grande RPG significa destinos visíveis que se tornam bairros reais exploráveis, conectados tanto na horizontal como na vertical. A cidade inicial é Clockgate Ward, apenas uma quadra de Old Uptown; cada um dos cinco distritos terá bairros próprios, ruas, casas/lojas, interiores selecionados, clientes e caminhos de exploração e retorno. O horizonte de protótipo é temporário e honesto, não o jogo final; usar proxies por ID/topologia, qualidade/streaming medidos. Não é necessário abrir toda residência privada. Consulte [diretriz](world/UPTOWN_PLAYABLE_WORLD.md) antes de qualquer expansão. Downtown mantém ambição equivalente e ordem UPtown First.


## Diretriz de produção D-SCALE-01
Uptown funcional completo antes de Downtown, ambos como metrópoles exploráveis de verdade. Progressão, sistemas e interfaces extensíveis por dados, gameplay, dados/segurança e acessibilidade desde fundação; acabamento final de arte e balanceamento em passes planejados. [Padrão](development/SCALABLE_PRODUCTION_STANDARD.md). [D-AUTO-01](prompts/GT-UPTOWN-AUTONOMOUS-FUNCTIONAL-ALPHA.md) é plano de produção local, não expansão de escopo de lore, monetização ou gate de release.
