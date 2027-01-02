# Registro de decisões

> **D-RESET-01 — prioridade vigente: Gravity First / reconstrução integral (30/12/2026).** [Despacho noturno GT-RESET-01](prompts/GT-RESET-01-GRAVITY-FIRST-FULL-ISLAND.md) | [Party/Gravity Index](systems/GT-DPLAY11-PARTY-READINESS.md) | [Identidades regionais](world/GT-RESET01-ISLAND-IDENTITY.md). O criador + ChatGPT orientam decisões de produto; Claude executa, corrige e escolhe soluções técnicas dentro do contrato, não muda a visão sem aprovação. Nova identidade RPG de aventura gravitacional (D-PLAY-04–10), não delivery-first/facção obrigatória. Primeira ilha Gravity Town inteira reconstruída, não fatia; prioridade A macro integral → B tutorial/Instituto → C party/prontidão → D QA e candidata. Tarefas futuras ficam em design. A autorização local só se inicia com despacho do criador; sem microaprovações durante a fila, sem publicar/merge main/settings/gastos/dados reais. Preservar baseline e evidências; não apagar histórico. Esta decisão prevalece sobre filas, escopos e direção antigos conflitantes abaixo; critérios de segurança, direitos e QA proporcional D-FAST-02 seguem vigentes. 

D-RESET-01 — BASELINE de produto e escopo local noturno; D-PLAY-11 — BASELINE de conceito social, tuning/capacidade e critérios de encontro em EXPERIMENTO; D-PLAY-04–10 — direção de produto adotada para primeiro marco, detalhes de regiões futuras seguem ABERTO. D-001/D-002 e a sequência de tarefas delivery-first/facção obrigatória estão SUPERSEDED no que conflitam; decisões de infraestrutura seguem preservadas. 

Estados: BASELINE (direção aceita em conceito), EXPERIMENTO (a testar), ABERTO (sem decisão), SUPERSEDED (substituída). Uma baseline guia o projeto, não comprova implementação.

| ID | Estado | Decisão | Motivo |
|---|---|---|---|
| D-001 | BASELINE | GRAVITYTOWN é um RPG multiplayer Roblox de entregas e domínio da gravidade, com progressão vertical de simulator. | Identidade própria, loop claro. |
| D-002 | BASELINE | UPtown (ordem, heróis) e Downtown (rebeldes/vilões) fazem parte do mesmo universo; escolha inicial de facção. | Narrativa e rivalidade. |
| D-003 | BASELINE | Entregas são atividade econômica e narrativa principal; exploração e combate servem ao loop. | Não diluir o diferencial. |
| D-004 | BASELINE | Gravidade UP e DOWN sincronizadas por servidor, controláveis por equipamentos; arquitetura permanece fixa. | Fenômeno coletivo e legível. |
| D-005 | EXPERIMENTO | 60s DOWN + 60s UP, avisos dentro do ciclo, dia acelerado. | Preserva a fita em que a inversão ocorre às 18h e dura um minuto; testar ritmo, não fixar arbitrariamente. |
| D-006 | BASELINE | Sem PvP obrigatório em hubs e contratos comuns; PvP opt-in em zonas disputadas. | Evita griefing e permite progressão casual. |
| D-007 | BASELINE | Lados assimétricos em estética/contratos mas equivalentes em potencial de progressão. | Evita desequilíbrio de população/economia. |
| D-008 | BASELINE | Credits, Reputation e Gravity Parts: três recursos com propósitos distintos. | Economia legível. |
| D-009 | EXPERIMENTO | Potência, controle, ancoragem, gancho e capacidade de carga independentes; upgrades não eliminam decisões. | Skill + progressão. |
| D-010 | BASELINE | Monetização cosmética e vantagens moderadas de PvE/progressão podem existir; competição equilibrada. Itens essenciais acessíveis sem pagamento. | Comercialmente sustentável sem dominar PvP. |
| D-011 | BASELINE | Validação graybox vem antes de produção de arte e do mundo completo. | Reduz retrabalho. |
| D-012 | BASELINE | A estética original das fitas: aconchegante, retrô industrial, relógios, redes, corrimãos, comércio; Downtown contraste próprio. | Coesão audiovisual. |
| D-013 | BASELINE | Lore, nomes, personagens, cenários, música e arte próprios; inspiração temática sem recriar obras existentes. | Identidade e respeito a direitos autorais. |
| D-014 | EXPERIMENTO | Hubs, The Divide, distritos superiores/inferiores; mapa compacto no protótipo. | Mundo expansível e vertical. |
| D-015 | ABERTO | Título comercial definitivo, nomes finais, altitudes, valores de balanceamento, preço de produtos e limites de população. | Precisam de pesquisa/testes. |
| D-016 | ABERTO | Troca de facção após tutorial/segundo slot; progresso permanente separado por personagem e sem abuso. | Resolver antes de produção de persistência. |
| D-017 | BASELINE | Repositório como memória persistente; PRs/testes, status honesto, revisão com evidências. | Colaboração ChatGPT/Claude/criadores. |

Para nova decisão: data, autor/equipe, ID, contexto, alternativas, decisão, impacto, documentos afetados, status. Não alterar baselines silenciosamente.

## D-018 — BASELINE: referência visual obrigatória (2026-12-25)
Pedido dos criadores: buscar realismo de RPG preservando identidade estética Roblox e retroindustrial das fitas. Biblioteca original v1 em [references/README.md](references/README.md): 9 pranchas, 36 quadrantes. Usar conceito visual específico por asset antes da modelagem de produção, com ID, painel e caminho no prompt. Realistic-stylized é alvo de materiais/luz/arquitetura; personagens conservam proporção blocada Roblox. Otimização e gameplay determinam implementação, não copiar renders literalmente. Não expandir GT-001 ou iniciar features futuras antes do gate. A estética e quality gate são baseline; detalhes, nomes, medidas e modelos permanecem sujeitos à validação.

## Decisões técnicas do GT-001 (2026-12-25, Claude, a validar pelos criadores no gate)

| ID | Estado | Decisão | Alternativas e motivo | Impacto |
|---|---|---|---|---|
| D-019 | EXPERIMENTO | O movimento usa o Server Authority do Roblox (`Workspace.AuthorityMode = Server`): o servidor simula, o cliente prevê e o motor corrige. O cliente envia só botões, sem nenhum RemoteEvent. | Forças no cliente dono do avatar seriam simples, mas confiariam na posição enviada por ele. Um validador próprio seria mais código e pior resposta. | Toda mecânica de movimento futura entra em `ReplicatedStorage.GravityLab.Simulation`, com estado em atributos e tempo de `time()`. |
| D-020 | EXPERIMENTO | `Workspace.Gravity` nunca muda. Cada avatar ou objeto marcado recebe um único impulso corretivo por passo, com teto de velocidade e entrada gradual de 0,75 s na virada. | Inverter a gravidade global afetaria o que não deve se mover. Objetos de força (`VectorForce`) precisam de limpeza e podem se acumular. | Nada fica para limpar em morte, reset ou saída. |
| D-021 | EXPERIMENTO | O servidor publica um snapshot com início e fim da fase, e todos calculam a fase a partir dele. `phaseId` ímpar é DOWN e par é UP. | Contadores por cliente se desencontram, e um evento por virada se perde para quem entra depois. | Entrada tardia e respawn saem certos sem código extra. |
| D-022 | EXPERIMENTO | Zonas estáveis (abrigo e docas) têm gravidade sempre DOWN, e todo checkpoint fica dentro de uma. | Sem elas, a recuperação durante UP jogaria o avatar para cima de novo. | GRAVITY.md já prevê "área estável". Os hubs futuros podem reutilizar a regra. |
| D-023 | EXPERIMENTO | O Humanoid padrão continua responsável por andar, pular e equilibrar. | A Character Controller Library exige configuração manual no Studio, e o protótipo não precisa dela. | Reavaliar se o GT-002 pedir movimento que o Humanoid não faça. |
| D-024 | EXPERIMENTO | O place é gerado do código por `tools/build-place.ps1`, a partir de um `default.project.json` no formato do Rojo. | O Rojo não está instalado na máquina de desenvolvimento, e a tarefa pede para não exigir ferramenta ausente. | Edições feitas no `.rbxlx` se perdem. Dá para adotar o Rojo depois, após validar. |
| D-025 | EXPERIMENTO | Ao entrar, os controles só abrem quando o relógio do cliente alinha com o do servidor, com limite de 8 s. O jogador vê `Getting ready...` e espera dentro do abrigo. | Sem isso, os primeiros apertos chegam tarde e a âncora aparece e some. Compensar o atraso no servidor exigiria confiar no tempo enviado pelo cliente. | Espera medida de 3,4 s com 200 ms de ping. A futura tela de entrada pode cobrir esse tempo. |

D-005 (60/60) segue EXPERIMENTO: o ciclo real foi executado e cronometrado, mas o ritmo ainda não foi julgado por jogadores.

## D-026 — EXPERIMENTO: ritmo útil em ambos os sentidos (2026-12-25, revisão ChatGPT)
Contexto: no v01 o avatar chega ao alto em ~35 s e fica em voo solto perto do limite superior por parte de UP; não havia tarefa no graybox. Alternativas: encurtar ciclos arbitrariamente, teleporte ou manter a fantasia e tornar a espera útil. Testar 60/60 atual com rota térrea acessível sempre, UP de propósito, retorno DOWN, doca estável e contratos/upgrade enquanto aguarda. Medir tempo ocioso, sucesso e ganho/min. GT-002, sistemas de entrega, GDD; não confirmar diversão sem playtest.

## D-027 — EXPERIMENTO: economia de sessão, carga autoritativa e primeira melhoria (2026-12-25, revisão ChatGPT)
GT-002 deve testar uma instância ativa/owner, representação visual anexa sem interferir nas forças, cancelar com R/auto-resgate/reset/leave para impedir atalho, reward idempotente server-only fora da resimulação, três rotas e uma melhoria de controle lateral. Alternativa: caixa solta/physics completa e catálogo ampliado, mais complexos antes do loop. Números 100/140/140 Credits, 1/2/2 rep, upgrade 300 e +15% controle são hipóteses com config central, ajustar por testes; sem facção definitiva, Robux, save ou combate. Impacto: prompt GT-002, D01–D12 e QA.


## D-028 — BASELINE: as quatro fitas são canon visual primário de UPtown (2026-12-25, orientação de design)
Criador pediu aproveitar beleza e mecânicas dos vídeos originais. Foram analisados quatro clipes e arquivados 12 fotogramas de referência, não as fitas inteiras. [Catálogo](references/VHS_UPTOWN_CANON.md): preservar identidade cultural e arquitetônica (cidade adaptada à gravidade), usar as pranchas complementares para desenvolvimento e adaptar ao desempenho Roblox. Não mudar cronologia/jogabilidade com base em estética cinematográfica. Fontes originais 3D/geradores não verificadas; auditoria pelo executor. Impacto: ART_DIRECTION, catálogo, GT-002/003/006, sem alterar escopo da implementação.

## D-029 — EXPERIMENTO: elementos das fitas na primeira entrega (2026-12-25)
Roof 7 como nome provisório de Upper Dock, etiqueta de destino na caixa, clip LOCKED como feedback do pickup validado, placa diegética ligada ao relógio de fase existente e cabo de ancoragem. Fazem o mesmo loop GT-002 com identidade e feedback, não exigem um novo sistema de carga solta. Recuperação de caixas em rede e lift físico são planejamentos GT-007/009 e GT-008 respectivamente; sem aprovação de escopo adicional. Testar legibilidade e preservar caps, segurança e desempenho.

## D-030 — BASELINE: reuso da biblioteca autoral UPtown (2026-12-25)
PR #5 entrega 136 GLBs/38 materiais/manifestos e geradores. Reusar lote exato no slice e manter os originais, não recriar nem importar tudo; READY não é PASS de runtime. Primeira arte: Dispatch, Mara, Roof7 compacta e itens das fitas. Priorizar layout/colisões, pipeline reproduzível, sem upload permanente/publicação sem autorização. Ver GT-002-ASSET-INTEGRATION e A01–A09. Fallback registrado se importação bloquear; aprovação de arte exige evidência.

## D-031 — EXPERIMENTO: layout mínimo + cargo por rota e Mk II único (2026-12-25)
Dispatch e Mara dentro de SZ_GROUND, Roof 7 na SZ_UPPER (frente/awning adaptada), acesso via Launch e abertura existente. Caixa Roof7 exclusiva UPPER; CrateMedium genérica reetiquetada LOCAL/RETURN. Arnês mínimo e dial de pulso originais só onde asset falta. Clock único, lock visual, proxies existentes. Preserva economia D-027 e 60/60, validar em playtest. Nenhum novo mapa/rig/lançador.

## D-032 — EXPERIMENTO: arte montada em cada cliente, sem upload (2026-12-26, Claude, a validar pelos criadores)
Contexto: não há autorização para upload permanente, e o conteúdo criado em tempo de execução não fica salvo no `.rbxlx`. Decisão: o place leva malhas e texturas de cor como dados compactos, cada cliente monta as peças uma vez e o servidor replica só marcadores. Alternativas: upload (exige autorização específica); montagem no servidor (testada e rejeitada, porque fazia o recém-chegado perder a primeira ancoragem); blocos simples (perdem a identidade das fitas). Impacto: `src/gt002/client/UptownArt.luau` é o único ponto que muda se os uploads forem autorizados. Limites: sem relevo de material e com 3 a 5 s de montagem ao entrar. Não testado em experiência publicada nem em celular.

## D-033 — EXPERIMENTO: GT-002 em place próprio, sobre o código do GT-001 (2026-12-26, Claude, a validar pelos criadores)
`gt002.project.json` reutiliza `src/` do GT-001 sem alterá-lo e acrescenta `src/gt002/` e a luz de fim de tarde das fitas. O build do GT-001 continua reproduzível com o hash aprovado. Alternativa: evoluir o mesmo place, o que apagaria a base de comparação.

## D-034 — BASELINE: UPtown First — metrópole superior antes de Downtown (2026-12-26)
Direção expressa dos criadores: maximizar UPtown e torná-la jogável antes de descer, ambas cidades realmente grandes e visualmente distintas. Preserva D-001–D-003 e a escolha final de facção; substitui a ordem anterior GT003 imediatamente após GT002. GT002.B conclui core delivery e hero strip; GT-U01–U06 expande cinco bairros superiores (Old UPtown, Upper District, Hanging Gardens, Cloud Harbor, Sky Capital) com GT004/005 e sistemas aprovados, gate U com revisão de criadores e QA. Depois GT003/Downtown; Zenith futura expansão. Nomes/quantidades/tuning e escopo final U são propostas, não resultados. [Masterplan](world/UPTOWN_MASTERPLAN.md), [roadmap](PROJECT_ROADMAP.md), [REF-U01](references/boards/REF-U01-uptown-metropolis.png) (conceito original IA, não gameplay). Nenhum gate de mobile/publicação alterado por esta decisão.

## D-035 — BASELINE: teste em celular físico adiado (2026-12-26, decisão dos criadores)
"Autorizamos o adiamento do teste físico mobile para o primeiro playtest privado completo." GT-001-T1 fica **NOT RUN e sem aprovação**. Deixa de bloquear o GT-002.B e volta a ser obrigatório no primeiro playtest privado completo. Não autoriza publicar.

## D-057 — BASELINE: place privado para o teste no celular (2026-12-26, decisão dos criadores)
Os criadores autorizaram um place **novo e privado** com a build C, só para o teste no celular. Usar um place existente poria outro projeto em risco. Não vale para outra build, convites, lançamento público nem mudança de permissões. [Registro](development/qa/GT-ROBLOX-PUBLISH-AUDIT.md#publicação-privada-autorizada).

## Decisões técnicas do GT-002.B (2026-12-26, Claude, a validar pelos criadores na revisão)

| ID | Estado | Decisão | Alternativas e motivo | Impacto |
|---|---|---|---|---|
| D-036 | EXPERIMENTO | O núcleo do GT-001 evolui no lugar: correção B2 e multiplicador de manobra aérea. Ajusta a D-033. | Copiar o núcleo para o GT-002 criaria duas físicas para manter. | `build/GravityLab.rbxlx` continua sendo o arquivo aprovado, byte a byte. Para reconstruí-lo, use o commit `90125c8`: o código atual gera outro hash. |
| D-037 | EXPERIMENTO | Depois de entregue, o Local só volta ao quadro na próxima virada. | A especificação pedia Local sem espera, mas também que ele não fosse a única rota eficiente. Medido sem limite: 2.173 Credits/min, contra 220 na rota completa. | Continua possível em UP e em DOWN. Para desligar: `oncePerPhase = false` em `DeliveryConfig`. |
| D-038 | EXPERIMENTO | O cliente pede com ação e um ID; o servidor decide todo o resto. O contrato é um estado, e a caixa só o mostra. | Caixa física solta exigiria resgate, posse e colisão antes de o loop ser validado. | Pagamento único por contrato. Reset, `R`, queda ou saída encerram sem pagar. |
| D-039 | EXPERIMENTO | O alcance dos balcões no servidor é um pouco maior que no cliente (6,5 e 5 studs). | O servidor vê o pouso um instante depois. Sem a margem, a primeira entrega após pousar era recusada. | Dois balcões nunca ficam ao alcance ao mesmo tempo; há teste para isso. |
| D-040 | EXPERIMENTO | Fachadas, piso e skyline vêm de um kit gerado por código, ao lado de recortes da biblioteca UPtown. | Usar só a biblioteca não fechava a rua sem importar prédios pesados. | Geometria original, sem upload. Os GLBs não mudaram. |
| D-041 | EXPERIMENTO | Um arquivo de dados por distrito, e serviços que não conhecem contrato, balcão ou bairro pelo nome. | Criar já um sistema de distritos seria antecipar o GT-U01. | Novo bairro: um JSON e entradas em `DeliveryConfig`. Nenhum distrito futuro foi implementado. |
| D-042 | EXPERIMENTO | A câmera para antes de fachadas, toldos, pilares e portão, por cálculo próprio. | A câmera do Roblox ignora paredes invisíveis e entrava nas lojas. | Só aproxima. A direção escolhida pelo jogador não muda. |

A interpretação da D-037 e o ritmo de ganho (Mk II em cerca de 2 min no melhor caso, contra a hipótese de 5–10) pedem a opinião dos criadores.

## Decisões técnicas do GT-U01 (2026-12-26, Claude, a validar pelos criadores na revisão)

| ID | Estado | Decisão | Alternativas e motivo | Impacto |
|---|---|---|---|---|
| D-043 | EXPERIMENTO | O quarteirão cresce em volta da geometria do laboratório, sem alterá-la. | Refazer o térreo daria mais liberdade, mas invalidaria a física já testada. | As suítes do GT-001 e do GT-002 continuam valendo no mesmo place. |
| D-044 | EXPERIMENTO | **Coberto é seguro.** Toda zona estável tem um telhado sólido, e toda área aberta termina em uma rede. | Zonas invisíveis confundem: o jogador não teria como saber onde a gravidade o levaria. | Regra de leitura para os próximos bairros. Há teste automático dos dois lados. |
| D-045 | EXPERIMENTO | Dois contratos locais, Clock Parts e Fresh Fruit: 120 Credits, 1 Rep, uma vez por fase. | Eram os dois destinos extras permitidos no plano. Sem o limite por fase, renderiam mais que as rotas verticais. | Dão o que fazer durante a espera (D-026), mas o Mk II cai para 51 s no melhor caso. |
| D-046 | EXPERIMENTO | Moradores são cenário: respiram, olham e acenam. Sem diálogo, rota ou IA. | Rigs completos custam caro e não são deste marco. | Ficam sempre sob telhado, com um volume fixo que impede atravessá-los. |
| D-047 | EXPERIMENTO | O ponteiro da torre dá uma volta por fase de gravidade, não por hora do dia. | Um relógio comum seria só enfeite. | A mesma leitura do HUD, à distância e sem texto. |
| D-048 | EXPERIMENTO | Uma build nova para cada marco. O script de construção recusa os nomes congelados. | Sobrescrever apagaria a comparação e o ponto de retorno. | O GT-002.B se reconstrói pela tag `gt-002b-checkpoint-a`. |

## Decisões técnicas do GT-004-U (2026-12-26, Claude, a validar pelos criadores na revisão)

| ID | Estado | Decisão | Alternativas e motivo | Impacto |
|---|---|---|---|---|
| D-049 | EXPERIMENTO | O turno só observa: uma regra pura no cliente lê o estado que o servidor já envia. | Um tutorial no servidor teria poder sobre dinheiro, posição ou relógio. | Não paga, não teleporta, não pede nada ao servidor. Pular, retomar ou fazer fora de ordem sempre funciona. |
| D-050 | EXPERIMENTO | Segurar um anel com mais de 22 s de DOWN pela frente já conclui a lição. | Obrigar a esperar a virada criaria até um minuto parado. | Quem chega perto da virada vive a cena completa; quem chega cedo segue trabalhando. |
| D-051 | EXPERIMENTO | O nível gráfico segue o tempo medido de cada quadro, nunca o tipo de entrada. | Toque não é sinônimo de aparelho fraco. | Três níveis e `AUTO`. Nenhum altera colisão, anel, balcão, placa ou rede. |
| D-052 | EXPERIMENTO | Materiais parecidos viram uma malha só, com a cor nos vértices. | Uma malha por material era o maior custo de desenho da cidade. | Menos draw calls com a mesma aparência. Continua sem upload. |
| D-053 | EXPERIMENTO | Sem permissão para malhas geradas, o jogo mostra os colisores com cores lisas. | O Roblox bloqueia `EditableMesh` em experiências publicadas até o dono permitir. Sem isso, a cidade publicada ficaria invisível. | Todo contrato continua jogável. A cidade completa publicada depende da permissão ou de assets enviados. |
| D-054 | EXPERIMENTO | O balcão da torre ganhou uma passagem e um checkpoint. | Quem voltava à praça durante UP ficava ilhado sob o toldo, sem caminho coberto. | "Coberto é seguro" vale também ali: a torre liga o balcão ao jardim e ao mercado. |
| D-055 | EXPERIMENTO | O horizonte são bairros em alturas diferentes, com neblina embaixo, e não anéis de casas. | Os anéis pareciam muralha e eram repetidos. | Silhueta mais forte com menos geometria. É cenário: nada ali é acessível ou prometido. |


## D-056 — BASELINE DE DIREÇÃO: metrópole real, não skyline final (26/12/2026, solicitação dos criadores)
O criador quer alcançar as casas/bairros que vê no horizonte e reafirmou que Gravitytown é um RPG gigante. A D-055 descreve a realidade provisória da build C, não um padrão final de mapa. Uptown será uma metrópole conectada em cinco distritos/sub-bairros com área horizontal e vertical, ruas, casas, destinos, interiores selecionados, caminhos e retornos funcionais. A paisagem de protótipo é proxy temporário com IDs e estado; não transformar todos os prédios em decoração nem prometer todo interior privado. Nova [diretriz](world/UPTOWN_PLAYABLE_WORLD.md) e [GT-U02.A](prompts/GT-U02A-ROOFLINE-TRAVERSAL.md) detalham conversão de trecho do horizonte. Próximo [GT005](prompts/GT-005-PERSISTENCE-WORLD-PREFLIGHT.md): finalizar playtest/QA C, persistência e desenho de conexões. Upper construído após gates; nomes, números e geografia de detalhe propostos. Sem antecipar Downtown ou publicar sem autorização específica.

## Decisões técnicas do GT-005 (2026-12-26, Claude, a validar pelos criadores na revisão)

| ID | Estado | Decisão | Alternativas e motivo | Impacto |
|---|---|---|---|---|
| D-058 | EXPERIMENTO | Um perfil por conta, com a trava de sessão na mesma chave e na mesma operação. Código próprio e pequeno, sem biblioteca externa. | Uma biblioteca pronta resolveria mais casos, mas seria uma dependência grande para um perfil de meia página. | Dois servidores nunca escrevem o mesmo perfil. Uma queda pode segurar a volta por até três minutos. |
| D-059 | EXPERIMENTO | Sem leitura não há gravação: perfil ilegível vira visita de convidado. | Começar do zero e gravar por cima apagaria o progresso verdadeiro. | O jogador perde a visita, nunca o histórico. |
| D-060 | EXPERIMENTO | Caixa em mãos, posição e fase não são salvas. | Salvar a caixa permitiria duplicar entrega entre servidores. | Quem sai no meio de um contrato o perde, sem multa. |
| D-061 | EXPERIMENTO | O teste grava em um armazém separado, `CourierProfiles_Test1`. | Misturar com o de lançamento traria progresso de teste para o jogo real. | O progresso do teste será descartado, salvo decisão contrária. |
| D-062 | EXPERIMENTO | Certified Courier pede 7 Rep e as três rotas básicas, sem custo. | Vender a licença competiria com o Mk II e abriria porta para compra. | Quem termina o primeiro turno já a tem. Recomendo que licença tranque trabalho, e não rua. |
| D-063 | EXPERIMENTO | A cidade é uma malha: cada distrito com pelo menos dois caminhos, em alturas jogáveis no lugar das altitudes literais. | Uma linha de distritos obrigaria a refazer o mesmo caminho; as altitudes literais dariam minutos de subida. | [Topologia](world/UPTOWN_TOPOLOGY.md), com quatro perguntas aos criadores. Nada foi construído. |
| D-064 | EXPERIMENTO | Toda travessia tem um caminho coberto que funciona nas duas fases; a gravidade é o atalho. | Só o atalho deixaria o jogador esperando até um minuto. | Medido no blockout: 40,7 s a pé, 32,8 s em UP. |
| D-065 | EXPERIMENTO | Redes se encostam: rede com rede, com fachada e com telhado. | No blockout, cada fresta entre duas redes virou uma saída para o céu. | Regra para os próximos bairros, com varredura automática. |
| D-066 | EXPERIMENTO | O cliente segura cada toque em `HOLD ON` e `BACK TO SAFETY` até o servidor confirmar que o viu, no máximo 0,6 s. | Um toque curto podia cair num engasgo do servidor: o avatar aparecia preso e era solto logo depois. | O cliente continua mandando só estado de botão. Dois toques separados por menos que isso contam como um. |

## D-SCALE-01 — BASELINE: Functional Complete First / produção escalável (26/12/2026, criador)
Criador reafirmou: construir os mundos e sistemas minimamente completos funcionalmente, com fundamentos extensíveis, e refinar arte/balanceamento em passes planejados. Uptown primeiro, depois Downtown, depois integração e progressão ampla; não paralisar por cosmética nem refazer bases a cada região. Segurança, dados, controles/legibilidade, gates e desempenho são desde a fundação; não lançar features falsas nem prometer ausência absoluta de bugs. [Padrão permanente](development/SCALABLE_PRODUCTION_STANDARD.md). Próximas tarefas devem usar interfaces/configs/IDs estáveis/migrações e uma prova de extensão conforme domínio. [Política de sustentabilidade GitHub](development/REPOSITORY_ASSET_POLICY.md) preserva builds e masters de vídeo; otimizar preventivamente e avaliar storage de novos binários, sem remover histórico, LFS massivo ou force push sem autorização específica. Não mudar escopo de publicação. Decisão com identificador próprio para evitar colisão com D-057 e decisões em elaboração na branch C/GT005.


## D-AUTO-01 — produção local autônoma de Uptown (26/12/2026, nova direção do criador)
O criador pediu máximo avanço enquanto ausente, por etapas encadeadas e sem necessidade de revisão entre candidatos locais. Quando receber o prompt diretamente dele, Claude pode executar os candidatos locais E–J na ordem de dependências, corrigir problemas, checkpointar PRs/commits e guardar filmagens, sem aguardar gate estético. Isso substitui apenas a pausa humana entre candidatos locais; os gates técnicos reais, U-GATE, aprovação de lançamento, publicação/visibilidade, API/meshes, dados reais e custos continuam separados. Publicação D só se especificamente autorizada; E+ permanece local. Se P0/P1 bloqueia dependentes, corrigir ou isolar e avançar somente em trabalho independente. Nomes/altitudes/topologia e licenças de planejamento são hipóteses reversíveis conforme prompt, não canon final. Não começar Downtown antes do U-GATE. Fonte: [fila e critérios](prompts/GT-UPTOWN-AUTONOMOUS-FUNCTIONAL-ALPHA.md) e [auditoria](development/GT-005-REVIEW-AUTONOMOUS-HANDOFF.md). Não substituir status de execução posterior.

### Decisões de execução da build E (26/12/2026, reversíveis)
| ID | Tipo | Decisão | Motivo | Consequência |
|---|---|---|---|---|
| D-067 | EXPERIMENTO | Um bairro é uma planta em JSON mais um módulo de conteúdo; nenhum sistema conhece bairros pelo nome. | Quinze bairros com código próprio seriam quinze lugares para o mesmo defeito. | A suíte `WARD` e o verificador valem para todos. |
| D-068 | EXPERIMENTO | As ruas do guia são calculadas no build, a partir dos pisos cobertos que o verificador percorreu. | Pontos à mão se perdem a cada mudança de planta. | Se uma rua fecha, o build falha. |
| D-069 | EXPERIMENTO | O bairro detalhado aparece a 72 studs e sai a 90; mais longe, uma silhueta leve. | Com todos os bairros abertos, desenhar tudo não caberia no orçamento. | Custo depende dos vizinhos, e não do tamanho da cidade. |
| D-070 | EXPERIMENTO | A licença tranca o trabalho, e não a rua: qualquer um passeia pela Roofline. | Portão fechado sem motivo visível frustra; o trabalho pago já dá a razão de voltar. | O quadro diz qual licença falta. |
| D-071 | EXPERIMENTO | O ganho por minuto de um bairro novo fica na faixa dos contratos antigos. | Se cada bairro pagasse mais, os anteriores morreriam. | Um teste unitário compara os ganhos. |

### Decisões de execução da build F (26/12/2026, reversíveis)
| ID | Tipo | Decisão | Motivo | Consequência |
|---|---|---|---|---|
| D-072 | EXPERIMENTO | De outro bairro, a mais de 100 studs, só se desenham paredes, telhados, janelas acesas e marcos. | Com quatro bairros abertos, 54 de 696 vistas passavam do orçamento. | Vale para qualquer bairro, sem lista por bairro. |
| D-073 | EXPERIMENTO | Toda coluna de gravidade tem a rua do guia até a soleira. | O guia cortava caminho por dentro de casas. | O verificador falha se a soleira não for alcançada. |

### Decisões de execução da build G (26/12/2026, reversíveis)
| ID | Tipo | Decisão | Motivo | Consequência |
|---|---|---|---|---|
| D-074 | EXPERIMENTO | Missão é uma lista de passos no módulo do bairro: falar ou entregar. | Um sistema só serve a todos os bairros. | História nova não exige código. |
| D-075 | EXPERIMENTO | O progresso da missão é um número por missão, com versão no nome. | Pagamento único e perfil antigo compatível. | Reescrever uma missão muda a versão e ela recomeça. |

### Decisões de execução da build H (26/12/2026, reversíveis)
| ID | Tipo | Decisão | Motivo | Consequência |
|---|---|---|---|---|
| D-076 | EXPERIMENTO | Todo morador com quem se pode falar é um endereço do guia, como um balcão. | Uma missão pode mandar o jogador a qualquer pessoa. | O verificador de plantas recusa um morador sem rua até ele. |

### Decisões de execução da build I (27/12/2026, reversíveis)
| ID | Tipo | Decisão | Motivo | Consequência |
|---|---|---|---|---|
| D-077 | EXPERIMENTO | Entregadores não colidem entre si; continuam colidindo com a cidade e com a carga física. | Dois jogadores no mesmo balcão, porta ou escada se empurravam, e quem chegava por cima caía. | Ninguém bloqueia uma passagem. Não há como empurrar outro jogador. |

### Decisões de execução da build J (27/12/2026, reversíveis)
| ID | Tipo | Decisão | Motivo | Consequência |
|---|---|---|---|---|
| D-078 | EXPERIMENTO | A fila D-AUTO-01 termina na build J. O preflight local da GT-U06 mede o que falta para o U-GATE, sem o aprovar. | Os 16 bairros existem; o que falta agora depende de gente, aparelhos e dados reais. | Economia, publicação e Downtown esperam a decisão dos criadores. |


## D-K-01 — direção de produção pós-J / U06 (27/12/2026)
Criador solicitou próxima etapa e referências de equipamentos. Após E–J existe mapa local 16 wards, 56 contratos, 12 quests, falta progressão. K0–K4 local: cinco ranks (CERTIFIED preservado), seis itens incluindo MK2, modalidades de carga, jornada integrada, compatibilidade/QA/escala. Preços, requisitos, stats e nomes tuning reversível. [Prompt](prompts/GT-U06-BUILD-K-FUNCTIONAL-COMPLETION.md) · [design](systems/GT-U06-PROGRESSION-AND-EQUIPMENT.md) · [REF-K01](references/boards/REF-K01-uptown-equipment.png). Playtest concentrado após K; U-GATE exige revisão/testes externos, Downtown bloqueado. Nenhum código implementado por este handoff, nenhuma publicação.

### Decisões de execução da build K (27/12/2026, reversíveis)
| ID | Tipo | Decisão | Motivo | Consequência |
|---|---|---|---|---|
| D-079 | EXPERIMENTO | As licenças são conferidas em ordem, no servidor, depois de cada entrega e missão e ao carregar o perfil. Contas antigas recebem o que já mereceram, sem pagar. | Uma licença nunca pode se perder por causa de um tutorial pulado ou de uma versão nova. | Mudar um requisito é mudar uma linha de dados; ninguém perde o que já tem. |
| D-080 | EXPERIMENTO | Possuir e vestir são coisas separadas, com quatro lugares no corpo e uma peça por lugar. Só se troca no chão, sem encomenda e em lugar seguro. | Efeitos somados sairiam do controle, e trocar no ar viraria um truque. | O perfil passa à versão 2; a migração 0 → 1 → 2 é explícita e testada. |
| D-081 | EXPERIMENTO | Servidor e previsão do cliente leem os mesmos seis números, com limites fixos. O ciclo, a gravidade do mundo e o limite de queda não estão entre eles. | Se os dois lados calculassem diferente, o avatar tremeria; sem limites, um valor errado quebraria a física. | Uma peça nova só pode mexer nesses números. |
| D-082 | EXPERIMENTO | A carga frágil perde condição só em pouso duro visto pelo servidor, e nunca chega a zero no pagamento: 70% é garantido. Reputação não muda. | Punir com perda total afastaria quem está aprendendo. | O Fragile Cargo Cradle vale o preço, mas ninguém precisa dele. |
| D-083 | EXPERIMENTO | A entrega expressa é um bônus de 20%, sem punição e sem licença que dependa dela. | Pressa obrigatória exigiria equipamento ou sorte com a fase. | Quem se atrasa recebe o normal. |
| D-084 | EXPERIMENTO | A arte dos bairros vem do servidor quando alguém se aproxima, em ritmo constante e o mais próximo primeiro. Ruas, colisões, argolas e balcões continuam sempre no lugar. | Cada pessoa baixava a cidade inteira para ficar em uma rua (GT-U06-N1). | A entrada leva menos dados. Quem chega de repente a um bairro vê a silhueta por alguns segundos. |
| D-085 | EXPERIMENTO | O capítulo se chama The Courier's Ledger: oito páginas sobre o que já existe, um título gratuito no fim e uma única missão nova. | A cidade já tinha as histórias; faltava dizer que elas formam uma. | Nenhuma moeda, passe ou prêmio pago foi criado. |
| D-086 | EXPERIMENTO | O guia conta a espera pela gravidade uma vez por virada, e não uma vez por rua. Quem está na rua aberta quando a fase vai virar é levado pela rua até o próximo toldo, e não em linha reta. | A jornada automática mostrou o guia mandando descer da Roofline até a praça para subir de novo, e apontando através de um prédio. | Vale para a cidade inteira. Os testes `Guide_Test` cobrem os dois casos. |


## D-L01 — continuação até a fase 5, 28/12/2026 (direção, proposta de execução)
A pedido do criador: revisar K e seguir desenvolvimento até Beta; corrigir impeditivos cedo, postergar refinamentos de aparência não críticos. K é candidata funcional superior, não aprovação de gate. [Revisão](development/GT-U06-K-DIRECTION-REVIEW.md), [L](prompts/GT-U07-BUILD-L-UPTOWN-GATE.md) e [plano M–T+](development/PHASES-3-5-PRODUCTION_PLAN.md) registram sequência, critérios e desenho inferior. A decisão não libera Downtown antes do U-GATE, publicação, permissões, gastos, Marketplace, DataStore real, main ou migração destrutiva do repositório; instruções do criador e evidência obrigatórias. Não perpetuar documentação desatualizada; histórico permanece. Não alterar runtime nesta revisão.

### Decisões de execução da build L (28/12/2026, reversíveis)
| ID | Tipo | Decisão | Motivo | Consequência |
|---|---|---|---|---|
| D-087 | EXPERIMENTO | O que foi pago, comprado ou concedido é gravado cerca de 1 s depois, e não no próximo salvamento comum. Preferências continuam esperando. | A confirmação podia levar uns 6 s. Um servidor que caísse nesse intervalo levava a entrega junto. | A janela de perda cai para cerca de 1 s mais o tempo do pedido. **Ela nunca é zero**, e nenhum texto do jogo promete que seja. São até 5 gravações rápidas seguidas por jogador, dentro do limite do Roblox. |
| D-088 | EXPERIMENTO | O servidor só entrega a arte dos bairros perto do avatar, pela posição que ele mesmo conhece. A cota é da conta, e não da visita. | Sair e entrar enchia a cota de novo, e um pedido podia vir de qualquer lugar da cidade. | Um cliente alterado não baixa a cidade inteira de uma vez nem ocupa a rede dos outros. |
| D-089 | EXPERIMENTO | O cliente monta a cidade em porções curtas, com uma parte do tempo de cada quadro. A parte só é maior enquanto o jogador ainda não tem controle. | A maior malha prendia um quadro por 33 ms com o avatar já andando (GT-U07-E1). | Montar a praça demora um pouco mais em troca de não travar. |
| D-090 | EXPERIMENTO | Um toque mais curto que um quadro também vale. O jogo ouve a própria tecla quando a ação do Roblox não a percebe. | Era perda real de comando: 3 de 10 toques reais sumiam enquanto a cidade era montada (GT-U07-E2). | Nada é apertado que o jogador não apertou, e nenhum toque conta duas vezes. |
| D-091 | PROPOSTA | A região (Uptown, Downtown) entra como dado, com uma interface só. Nenhuma pasta ou texto de Uptown muda de nome por causa disso. | Um renomeamento em massa arriscaria tudo o que já foi testado sem dar nada ao jogador. | [Preflight da fase 3](systems/GT-U07-PHASE-3-PREFLIGHT.md). Provado apenas com bairros de teste, que **não** vão no jogo. |
| D-092 | PROPOSTA | Downtown fica a leste e abaixo de Uptown, em 12 bairros, com 18 ligações, quatro patentes e o capítulo The Missing Address. | O plano M–P pede um desenho verificável antes de qualquer construção. | [Topologia](world/DOWNTOWN_TOPOLOGY.md) e [progressão](systems/GT-D-PROGRESSION-PLAN.md). Quatro perguntas esperam os criadores. **Nada foi construído.** |
| D-093 | EXPERIMENTO | No máximo 300 KB de arte viajam para um jogador de cada vez. A próxima peça sai quando o cliente diz que as anteriores chegaram. | Um ritmo fixo de 1,5 MB por segundo enche a fila de quem tem rede lenta, e o jogo inteiro espera atrás dela: até 16 s na build K e 3,7 s nas primeiras versões da L. | Numa rede ruim o jogo responde como se não houvesse arte, e os bairros vizinhos demoram mais para aparecer (cerca de 55 s em vez de 30 s, do mais perto ao mais longe). Na rede boa nada muda. |
| D-094 | EXPERIMENTO | Um pedido feito em movimento, e recusado só pelo lugar, espera até 0,6 s pelo próprio personagem. Quem está parado no lugar errado continua sendo recusado na hora. | Com 0,3 s de atraso o servidor vê o personagem alguns studs atrás. O primeiro aperto de um jogador novo no balcão se perdia. Aumentar o alcance deixaria dois balcões ao alcance de uma vez. | A regra é a mesma, com a posição que o servidor conhece. Pedidos seguintes esperam a vez, na ordem, e três entregas pedidas juntas pagam uma vez. |


### Decisões de execução da fase 3, M a P (29/12/2026, reversíveis)
| ID | Tipo | Decisão | Motivo | Consequência |
|---|---|---|---|---|
| D-095 | EXPERIMENTO | O lado (Uptown ou Downtown) é escolhido uma vez, no primeiro acesso, e fica no perfil (versão 3 do formato). Quem já tinha perfil é de Uptown, sem pergunta e sem perda. | O despacho pede uma escolha única nesta Alpha. | **D-016 continua aberta**: trocar de lado, ou ter um segundo perfil, ainda é decisão dos criadores. |
| D-096 | EXPERIMENTO | Os dois lados usam o mesmo código. Licença, equipamento, contrato, página e missão dizem a que lado pertencem. | Duplicar sistemas dobraria os defeitos. | Um bairro novo é uma planta e um arquivo de dados. O servidor recusa trabalho, compra e missão do outro lado. |
| D-097 | EXPERIMENTO | A silhueta de longe de um bairro só vai para quem é daquele lado. | Com os doze bairros novos, a entrada de Uptown passaria do limite de 25 MB. | O limite não mudou. Uptown entra com 25,0 MB e Downtown com 11,9 MB. |
| D-098 | EXPERIMENTO | Safe Door, Crane Chain e Brake Blocks dão 2 de Reputação, e não 1. | No papel sobrava 1 ponto antes do último degrau: quem pulasse uma missão teria de repetir trabalho. | Fazendo tudo uma vez, chega-se a 69 dos 65 pedidos. |
| D-099 | EXPERIMENTO | O Tether Core usa os mesmos números do Windrunner (sobe até 30, anda no ar a 18), com aparência e texto próprios. | Frear a queda perto de uma argola mudaria a física de todos os poços e pediria um protótipo separado. | Nenhum número novo de movimento. A ideia original fica no backlog. |
| D-100 | EXPERIMENTO | A escolha da última carta é guardada no perfil como número, uma vez, e só muda o que Sallow e Severin dizem. | O plano pede uma escolha que não mude progresso nem pagamento. | As três respostas pagam igual e fecham a mesma página. |
| D-101 | EXPERIMENTO | As duas encomendas expressas têm 90 s (Last Train) e 200 s (No Address) para o bônus. Atrasada, paga o normal. | O prazo tem de caber no caminho coberto, com a gravidade em qualquer lado. | Medido nas duas fases; ver o QA. |
| D-102 | PROPOSTA | As rotas de desafio de cada peça de equipamento de Downtown ficam para depois. | Eram opcionais, e a fila pedia primeiro os doze bairros funcionando. | Registradas no backlog como GT-D-G1. |
| D-103 | EXPERIMENTO | Só o último candidato vira arquivo congelado. M, N e O ficam como commits que refazem o mesmo arquivo. | Cada arquivo pesa cerca de 100 MB, e o GitHub recusa acima de 100 MiB. | A próxima região passaria do limite; compactado, o mesmo arquivo cai para 31 MB (GT-D-F1). |
| D-104 | EXPERIMENTO | The Divide são três bairros de região NEUTRAL. Neutro é um tipo de lugar: nenhum perfil pode ter esse valor. | O despacho proíbe tratar o neutro como facção. | O servidor recusa NEUTRAL como lado; a reputação vai para o lado de quem entrega. |
| D-105 | EXPERIMENTO | Contratos neutros têm um teto por jogador e por fase. | Sem ele, ficar no meio valeria mais que a própria cidade. | O número está em `DeliveryConfig`, à espera de gente de verdade. |
| D-106 | EXPERIMENTO | O elevador não é um piso físico que se move: o carro é desenhado pelo relógio comum, e quem está dentro é segurado no próprio lugar. | Um piso móvel empurra, esmaga ou lança quando servidor e cliente discordam. | Ninguém é movido contra a vontade; morrer, sair ou BACK TO SAFETY solta na hora. A escada ao lado cobre qualquer falha. |
| D-107 | EXPERIMENTO | Quem perde uma encomenda pode buscá-la, e ela paga 80%, sem bônus. O ajudante só recebe quando o dono entrega. | O resgate precisa de motivo para os dois, sem valer a pena perder de propósito. | Mesma dupla paga uma vez a cada 10 min, seis ajudas por hora. |
| D-108 | EXPERIMENTO | A carga grande paga 150 Credits a cada um dos dois, ou 125 a quem faz sozinho. | O despacho pede alternativa equivalente para quem está só. | A mesma Reputação nos dois casos. |
| D-109 | EXPERIMENTO | O Reclaimer e as ferramentas do pátio só agem sobre o que é do pátio. | Um inimigo que tocasse em contrato, dinheiro ou equipamento puniria quem só passava. | Sem dano, sem roubo, sem empurrão. Nenhuma ferramenta funciona contra outro jogador. |
| D-110 | EXPERIMENTO | Nas operações, os lados competem por páginas soltas; não há golpe entre jogadores. | É a interferência mínima que ainda cria disputa, e não dá para usá-la contra quem não se inscreveu. | Se faltar emoção no teste com gente, este é o primeiro ponto a rever. |
| D-111 | EXPERIMENTO | A espera entre dois pagamentos do mesmo trabalho é conferida no próprio pagamento, no `Ledger`. | O teste achou que pátio e operações pagavam antes da hora. | Vale para qualquer trabalho futuro, sem depender de cada sistema lembrar. |
| D-112 | EXPERIMENTO | Dados novos por avatar não vão mais na peça central do corpo. | Com Server Authority, os atributos de uma peça prevista somam no máximo 1.024 bytes; ela está quase cheia. | O elevador usa o Humanoid e o Tether usa o modelo. Um teste confere a folga. |
| D-113 | EXPERIMENTO | A escolha de The Same Manifest é entre selar e ler. As duas pagam igual. | Interesses opostos, sem vilão, e sem revelar a causa da inversão. | A resposta fica no perfil. |

**D-016 (trocar de facção) continua aberta.** O GDD descreve a escolha de lado como parte da visão final. O plano de Downtown foi desenhado para funcionar com qualquer resposta: proibir, permitir uma vez ou dar um segundo perfil.


## D-FAST-01 / D-NIGHT-02 — 29/12/2026, direção do criador
- D-FAST-01: reduzir overhead após quase 10 h relatadas em L. [Revisão](development/GT-U07-REVIEW-PRODUCTION-EFFICIENCY.md) + [política de testes proporcionais](development/PRODUCTION_EFFICIENCY_STANDARD.md): testar domínio alterado, regressão consolidada por fase, uma tentativa dirigida de flaky (adicionais justificadas), não refazer todos bairros/jornadas/vídeos em cada commit. Uma PR e candidata final + um vídeo de 60–120s por fila, preservação A–L, relatórios concisos, medir tempo por tipo. P0/P1 críticos permanecem bloqueadores de dependência. 
- D-NIGHT-02: após despacho direto, **autorização de desenvolvimento local isolado da fase 3 M–P sem exigir U-GATE externo antes de iniciar código**; supersede somente esse requisito histórico. U-GATE externo continua pendente. Não aprovar/promover/publicar, mexer em place privado/settings/API, DataStore real, compras, main ou remover dados. Testes reais somente depois de autorização específica, NOT RUN agora; não pedir durante sono. [Prompt noturno](prompts/GT-D-AUTONOMOUS-M-P-OVERNIGHT.md). Escopo M–P e parada local verificável sem iniciar fase 4. Decisões provisórias da noite: geografia/nomes da topologia de L, uma facção persistente sem troca nesta Alpha, legado UPTOWN intacto, Tether Core fallback seguro. D-016 final segue aberta. Não alterar runtime nesta revisão.


## D-FAST-02 / D-WORLD-01 (29/12/2026)
- D-FAST-02: após 49 rodadas/3h25 de testes na P, foco em QA por impacto, watchdog de precondição de segundo cliente 60s, progresso/log, cenários agrupados, uma regressão integrada na fase 4, sem jornadas históricas integrais se core inalterado; repetir só por mudança/risco. Um ZIP final, vídeo real 45–90s se viável, não bloquear por captura. [Padrão](development/PRODUCTION_EFFICIENCY_V2.md). Preservar A–P/masters. Gate externo e P0/P1 inalterados.
- D-WORLD-01: despacho Q–S local isolado, sem aguardar U/D-GATE externo para código local. Não publicar/merge/destruir/configurar/gastar; nenhuma aprovação de gate. Defaults reversíveis: NEUTRAL região, não facção, reputação neutra à própria com pré-requisitos preservados, circulação só neutral/home, D-016 não resolvida para final, logística voluntária e competição de objetivo opt-in normalizada (fallback PvE explícito), não monetizar. [Fila](prompts/GT-W-AUTONOMOUS-Q-S-WORLD-ALPHA.md). [Revisão da P](development/GT-D-REVIEW-WORLD-ALPHA.md).


## D-EXPERIENCE-01 (29/12/2026) — direção Experience First
- Criador testou tarefas e identificou mover-se lentamente, muita UI e falta de grande entrada/ilha. Após auditoria S, Fase 5 passa a ter T1 (vertical slice de movimento, entrega, minimapa, HUD e terminal vivo), T2 (escala das regiões/arte/recompensa e atividades), T3 (balance, QA real e release candidate). Estratégia proposta/agora documentada, não runtime. Fase 4 local não é aprovação real. Hipóteses de movimento e world art reversíveis, validar com usuário antes de escalar; reutilizar geografias/IDs/contratos e manter facções. Nenhuma monetização/publicação/settings. [Bible](systems/GT-B01-EXPERIENCE-BIBLE.md) · [T1](prompts/GT-B01-T1-PLAYABLE-EXPERIENCE.md) · [referências](references/PHASE5_EXPERIENCE_BOARDS.md).


## D-ART-01 — Visual Canon Lock (29/12/2026, BASELINE explicitamente aprovada)
Criador aprovou as três novas imagens (GT-B01-WORLD-01, GT-B01-FLOW-02, GT-B01-HUD-03) e determinou fidelidade máxima ao universo, estilo e qualidade visual. [Canon Lock](references/VISUAL_CANON_LOCK.md) substitui interpretação vaga; manter originalidade, geometria/visual jogáveis, adaptação técnica necessária, desempenho e requisitos funcionais. T1 exemplar, T2 escala após breve revisão do jogador; aprovação estética conceitual não é aprovação de build, gate externo ou publicação.

## D-T1-01 a D-T1-05 — escolhas do executor na T1 (29/12/2026, HIPÓTESES, para o criador confirmar ou mudar)
- **D-T1-01, o Grande Terminal fica na primeira rua, e não em Tramshed.** O pedido era reconhecer a prancha ao entrar no jogo, e quem escolhe Uptown nasce nesta rua. O saguão ocupa o antigo pátio ao sul, que não tinha contrato nem morador. Os balcões mudaram de lugar, com os mesmos IDs: `DISPATCH_GROUND` de (0,5; −6,8) para (−6; 6,8), e `MARA_GROUND` de (0; 6,8) para (−6; −6,8). Contratos, preços, licenças, caminhos de queda e Roof 7 não mudaram. Uma consequência: o caminho coberto até o mercado, que dava a volta pela torre e pela galeria, agora passa pelo saguão e tem quase o tamanho do caminho pela rua (90 contra 85 studs). Quem vai à torre com a gravidade para cima ainda dá a volta (124 contra 79). O trem é cenário: nada nele empurra ou carrega jogador.
- **D-T1-02, movimento "FLOW":** 21 studs/s ao andar e 27 em corrida, que começa sozinha depois de 0,7 s em linha reta, sem tecla nova. O perfil antigo (16) continua no código como "S", para comparar os dois. Subida (26) e queda (60) não mudaram.
- **D-T1-03, pular mureta só onde há marca.** O avatar passa por cima correndo apenas em trilhos baixos marcados, com espaço livre conferido pelo servidor. Um valor desliga tudo. Sem corrida na parede, sem deslize.
- **D-T1-04, a tela mostra uma missão por vez.** O marcador com distância em studs saiu do padrão e virou o **Assist Mode**, no menu. O minimapa usa o mesmo mapa que o guia.
- **D-T1-05, malhas num formato menor.** O mesmo desenho ocupa cerca de um terço a menos, sem perda visível: Uptown baixa 22 MB para começar, e Downtown, 10. O limite de 25 MB não mudou.

## D-FLOW-01 — BASELINE de experiência / EXPERIMENTO técnico (29/12/2026)
Criador reafirma corrida rápida e bonita, gancho para escalar livremente e mundo que convida à descoberta. [Design de Gravity Flow e exploração](systems/GT-B02-GRAVITY-FLOW-EXPLORATION.md). Alternativa a corredores lentos e rota única: sprint expressivo, gancho de superfície ampla validada, rotas de habilidade ligadas à inversão, espaços alcançáveis e pontos de interesse úteis. Não interromper T1; playtest humano curto, depois prototipar gancho antes de escalar T2, respeitar física, autoridade, cargo, acessos e D-FAST-02. Parâmetros, sequência de ações e equipamento continuam EXPERIMENTO. Link externo ainda não reproduzido, pack de movimento só após confirmação de licença. Sem runtime/publicação/settings/merge nesta decisão.

## D-FLOW-02 — EXPERIMENTO / despacho local T1.5 (29/12/2026)
Criador forneceu gravação da corrida de referência e pediu uma tarefa sequencial antes de voltar para a revisão. [T1.5 — Freedom of Movement](prompts/GT-B01-T15-FREEDOM-OF-MOVEMENT.md): uma exceção restrita à espera humana de D-FLOW-01, depois de fechar tecnicamente T1, corrida expressiva (referência de qualidade, não cópia), gancho básico piloto e rota de descoberta jogável, QA proporcional. Arte WORLD-01/FLOW-02/HUD-03 preservada. Não interromper T1, nem escalar todos distritos ou iniciar T2/T3 global. Revisão humana conjunta após candidata local; nenhum gate externo aprovado. Sem alteração de runtime por esta decisão.

## D-T15-01 a D-T15-06 — escolhas do executor na T1.5 (29/12/2026, HIPÓTESES, para o criador confirmar ou mudar)
- **D-T15-01, o gancho pega em beiradas, e não em pontos marcados.** Toda beirada estrutural de Clockgate num raio de 38 studs serve, se o corpo couber no caminho e houver chão atrás dela. O jogador olha para o telhado, e o jogo escolhe a beirada mais perto da mira. Alternativa descartada: só argolas, que transformaria a cidade numa lista de botões.
- **D-T15-02, puxão curto, sem balanço.** O cabo leva até a beirada em cerca de 1,3 s, sobe por cima dela e larga em pé. Balançar em arco pediria outra física e outra câmera; fica para depois do playtest, se fizer falta.
- **D-T15-03, com a gravidade para cima o gancho segura.** Ele prende o corpo do lado de fora da beirada até o jogador soltar ou a gravidade voltar. Não anula a subida: quem solta continua subindo.
- **D-T15-04, o piloto é Clockgate, e o gancho é de graça.** Sem loja, menu ou licença nova. Fora dali a tecla explica que o gancho não vale. Os dados do equipamento podem mudar o alcance e a velocidade mais tarde, sem mexer na regra.
- **D-T15-05, corrida desenhada pelo chão percorrido.** Os passos vêm da distância, e não do tempo: o pé não patina em nenhuma velocidade. É código próprio. O vídeo de referência serviu de alvo de qualidade; nenhum ciclo, modelo ou arquivo de terceiros foi usado. As velocidades de 21 e 27 studs/s são as da T1.
- **D-T15-06, a rota vale sem pagar.** Lamplighters' Walk e o North Dial não dão créditos nem reputação. O ganho é o atalho até Roof 7, a vista e saber onde fica o próximo bairro. O contrato usado é o Upper Courier, que já existia, com o mesmo pagamento.


## D-ART-02 — BASELINE de direção / reconstrução artística Uptown (2026-12-29, MISTERS + ChatGPT)
O criador reprovou visualmente T1.5 após jogar; evidência, causas confirmadas e limites em [revisão humana](development/GT-B02-T2A-HUMAN-ART-REVIEW.md). Alternativas: retocar cores/props (rejeitada), expandir kit atual (rejeitada), reconstruir macro e exemplar, comparar e escalar (escolhida). [WORLD-04 e guia](references/GT-B02-WORLD-ART-DIRECTION.md) complementam D-ART-01, sem revogar identidade aprovada. T2.A READY após despacho; T2.B Uptown, T2.C Downtown/Divide e T3 dependem de evidência/feedback. Padrão visual novo substitui estética de redes-gaiola/pilares soltos, não as obrigações de segurança. Preservar runtime, conteúdo, branch anterior, assets próprios, QA proporcional. Sem publicação, gastos/settings/merge main. A proposta de mecanismo de sustentação visual é hipótese de lore, não novo sistema. Alterações artísticas não implementadas nesta decisão.


## D-PLAY-02 — BASELINE de direção de experiência / Fase 5 (2026-12-30 BRT, MISTERS + ChatGPT)
Feedback humano: gancho restrito, confusão temporal/minimapa e desejo de loop além de delivery. Criadores pedem provas iniciais que orientem facção, queda narrativa à cidade inferior, possibilidade de troca paga e eventos Uptown vs Downtown. Decisão: preservar D-ART-02 e sistemas, ampliar gancho por superfície apta/servidor, instrumento claro sincronizado, afinidade por escolhas (não performance), confirmação consciente gratuita antes de lock, cena original de contrapeso/Dropgate, evento voluntário de reguladores (não abates/mais caixas). Novo sentido de D-002/D-016 e escolha inicial em docs legados: prova afere afinidade e facilita a seleção; terceira facção não existe. Recomendação de produto: não forçar pagamento para corrigir escolha, transferência pós-lock por Robux é hipótese comercial a validar, considerar alternativa conquistável; mock somente, flag OFF, preço e autorização de implementação real pendentes. Valores/nomes propostos a testar. [Spec](systems/GT-B02-EXPERIENCE-EVOLUTION.md), [despacho noturno](prompts/GT-B02-T2AX-NIGHT-WORLD-EXPERIENCE.md). Candidato local A/B/C/D integrado se viável; T2.B/T2.C e T3 aguardam aprovação visual/experiência. Sem mudança de runtime nesta decisão.


## D-ART-03 — BASELINE de escopo (2026-12-30 BRT, MISTERS + ChatGPT)
Criador esclarece que a reforma deve ser praticamente um novo mapa e maior, não correção exemplar. Decisão: [FULL UPTOWN REBUILD](world/GT-B02-UPTOWN-FULL-REBUILD-SCOPE.md) substitui restrição de escopo de D-ART-02/T2.A; reconstrução integral dos cinco distritos e ampliação funcional. Meta de +50% de área útil é proposta mensurável, não compromisso de tamanho fixo. T2.B de propagação passa para bloco A do BIG PROMPT. B/C/D e gates externos preservados. Não há implementação runtime nesta decisão.


## D-ART-04 — BASELINE (2026-12-30 BRT, MISTERS + ChatGPT)
Criador reforça fidelidade à referência original e metrópole em escala RPG com rampas/avenidas longas e de verdade, habitantes circulando com respostas à gravidade e carga frágil que exige cuidado. [Living City](world/GT-B02-LIVING-CITY-ROUTES.md) integra bloco A do FULL UPTOWN REBUILD, preserva B/C/D, CargoRules e server authority. Números de largura, duração/densidade são hipóteses de design, não valores fixos. NPC ambiente visual e não colidente, não dano de carga por decoração. Design não executado/validado nesta decisão; preservar gates externos.


## D-T2AX-01 a D-T2AX-14 — escolhas do executor na GT-B02 / T2.A-X (30/12/2026, HIPÓTESES, para o criador confirmar ou mudar)
**Cidade**
- **D-T2AX-01, 15 bairros redesenhados e o miolo de Clockgate mantido.** Clockgate guarda o começo do jogo, a primeira entrega e as rotas da T1.5. Ali mudaram a rocha, os arredores e as fachadas de trás, e as redes saíram. Nomes internos, contratos, salvamentos e entradas foram preservados.
- **D-T2AX-02, a rocha das ilhas é terreno do Roblox gravado no arquivo.** Dá massa contínua, estratos e encostas sem milhares de peças. Um núcleo simples mantém a silhueta de longe.
- **D-T2AX-03, sem redes sobre as praças de Uptown.** Quem é pego no aberto sobe para o céu e volta ao último ponto seguro. A proteção vem de ruas cobertas, argolas e corrimãos. Alternativa descartada: redes mais discretas, que ainda fechariam o céu.
- **D-T2AX-04, os moradores são só imagem, em cada computador.** Não têm colisão e não pesam no servidor. Em troca, dois jogadores não veem as mesmas pessoas. Alternativa descartada: moradores no servidor, caros e capazes de atrapalhar entregas.
- **D-T2AX-05, um contrato novo e nenhum retirado.** STATION_GLASS leva vidro da praça até a estação mais alta, com a opção de rampa coberta ou de telhados.

**Gancho, relógio e mapa**
- **D-T2AX-06, o gancho acha sozinho onde pegar.** Toda beirada com chão atrás serve, em todos os bairros. A alternativa era marcar cada ponto à mão.
- **D-T2AX-07, a planta do minimapa sai do próprio mapa.** Se uma rua muda, o desenho muda junto. O verde-azulado significa "seguro nas duas fases".

**Prólogo**
- **D-T2AX-08, só as respostas contam para a afinidade.** Tempo, quedas e caminho ficam de fora. Pular a prova ou empatar tira a recomendação, e a pessoa escolhe olhando os dois lados.
- **D-T2AX-09, durante a prova não existe terceira facção.** A pessoa ainda não tem lado; para a arte e o ponto de volta, conta como Uptown.
- **D-T2AX-10, a queda para Downtown é uma cena no computador de quem joga.** O avatar já está seguro em Dropgate quando ela começa. Uma queda real poderia deixar alguém preso no meio.
- **D-T2AX-11, a troca de facção é só cálculo, desligado.** Sem preço, produto ou loja. A regra proposta pede 30 dias entre trocas.

**Convergence**
- **D-T2AX-12, é um segundo tipo da operação que já existia.** Mesma mesa, mesma inscrição, mesmo pagamento e mesmo intervalo. Não abre uma segunda fonte de créditos.
- **D-T2AX-13, conta por pessoa e por troca de gravidade.** Cada posto vale uma vez por fase, para fazer o time circular. A meta é por cabeça, então um time menor não perde por ser menor.
- **D-T2AX-14, um lado não bloqueia o outro.** O mesmo posto serve aos dois ao mesmo tempo. Com um só lado, vira cooperação.

### MASTER HANDOFF 03, S06.1 Capital Viva (01/01/2027)
**Do criador:** reforma espacial e arquitetônica autorizada, em ordem única, da A à D, sem parar entre elas; parada no fim para avaliação.
Escolhas técnicas do executor, dentro do contrato:
- **D-M03-33, as alturas seguem o contrato.** LAKE, PALACE e ROOFLINE diferem de 4 a 7 studs, para as ladeiras continuarem andáveis. Encerra a D-M03-31.
- **D-M03-34, a Arraia fica sobre o refúgio do norte**, a 58 studs do ponto pedido, porque ali há teto para ficar em pé. Não paga crédito. Conta quem ajudou, não o último golpe. Desce só com a cidade para cima e guarda as feridas.
- **D-M03-35, a carga à deriva não paga crédito.** Cada pessoa tem as suas caixas.
- **D-M03-36, o Fast Mode não projeta sombras.** Silhueta, água, sinais e avisos de golpe ficam iguais.
- **D-M03-37, bolsões estáveis nos pontos de retorno novos.** Ninguém volta de uma queda para cair de novo.
- **D-M03-38, nenhum preço mudou.** `LENS_CASE` ficou mais curta e paga demais por minuto: é pergunta ao criador.

### MASTER HANDOFF 03, S06 (01/01/2027)
Escolhas técnicas do executor; nenhuma muda valor, regra ou perfil salvo:
- **D-M03-29, a câmera da luta desloca, não gira.** Só perto do guardião, 3,6 studs para o lado. O jogador continua dono da câmera; com movimento reduzido ela chega mais devagar.
- **D-M03-30, as encostas ganham plantas, não construções.** A planta da ilha, as ruas e as rotas ficam como estavam.
- **D-M03-31, a forma da ilha vista de longe não foi mexida.** Ela difere das pranchas FLANK e ARRIVAL. Mudar isso muda o mapa: é pergunta ao criador, não acabamento.
- **D-M03-32, os sons seguem provisórios por exceção escrita.** Enviar os originais depende de escuta e autorização.

### MASTER HANDOFF 03, S05 (01/01/2027)
Escolhas técnicas do executor; nenhuma muda valor, regra ou perfil salvo:
- **D-M03-25, um índice só.** Provas, prontidão e exploração são a mesma página, com abas. Nenhum segundo painel de progresso.
- **D-M03-26, a língua começa pela da conta Roblox** e troca no menu. A escolha vale até sair; guardá-la exigiria um campo novo no salvamento.
- **D-M03-27, a prontidão aconselha e não tranca**, como antes.
- **D-M03-28, o agente anda e ajoelha só na tela de quem está na lição.** Não empurra ninguém e não decide nada no servidor.

### MASTER HANDOFF 03, S04 (01/01/2027)
Escolhas técnicas do executor; nenhuma cria economia, força ou relógio:
- **D-M03-21, uma pedra só dá registro.** Conta uma vez e não paga. O título é texto no painel. O que uma descoberta dá é decisão de vocês.
- **D-M03-22, o teto da galeria usa o que já existe.** É o campo VECTOR do Instituto, ligado pelo relógio da cidade. Nenhuma física nova.
- **D-M03-23, a placa aponta para a entrada do caminho**, não para o lugar em linha reta atravessando casas.
- **D-M03-24, o portão do porto está fechado e diz isso.** Nenhuma viagem simulada.

### MASTER HANDOFF 03, S03 (01/01/2027)
Escolhas técnicas do executor; nenhuma muda vida, dano ou prêmio:
- **D-M03-16, a pista desenhada é o golpe.** A largura sai da mesma regra que decide o acerto; não há aviso falso.
- **D-M03-17, a mira trava antes do salto** (`CR-0.2`): 0,28 s no guardião, 0,25 s no Driftling. Hipótese reversível, num só arquivo.
- **D-M03-18, âmbar em vez de vermelho** para o perigo, como na prancha, junto com forma e setas: não depende só de cor.
- **D-M03-19, as torres são descanso de verdade.** O guardião não persegue quem está a mais de 13,6 studs de altura; a torre tem 15.
- **D-M03-20, nenhum guardião regional.** A BOSS-02 espera a aprovação da Ilha 1.

### MASTER HANDOFF 03, S02 (01/01/2027)
- **Autorização do criador, 01/01/2027:** executar S02, S03, S04, S05 e S06 em sequência, sem pedir o comando entre elas, e parar na S06 para a aprovação da Ilha 1. Publicar, `main`, gastos, envio de áudio e Ilha 2 continuam fora.

Escolhas técnicas do executor:
- **D-M03-11, a plataforma é livre; a argola pede o gancho.** A linha é caminho público, como uma escada.
- **D-M03-12, uma rota só.** Três plataformas e um desvio. Nenhum outro bairro recebeu cabo.
- **D-M03-13, a linha não paga nada** e não dá velocidade: solta-se com a que se tinha, até o limite do dash.
- **D-M03-14, quem está na linha não sente a virada.** O relógio segue igual para todos.
- **D-M03-15, um poste de 46 studs** passa por cima do telhado da Star Road, para não cortar a arcada.

### MASTER HANDOFF 03, S01 (01/01/2027)
Escolhas técnicas do executor, dentro da prancha e do pedido.
- **D-M03-05, a lição usa o campo pessoal que já existia.** Nenhum relógio, força ou serviço novo. O servidor decide cada passo; a tela só mostra.
- **D-M03-06, o mortal é imagem.** O corpo físico não gira, e quem pediu menos movimento vê só uma inclinação e uma seta.
- **D-M03-07, quem já jogou tem o estabilizador e não repete a lição.** Nenhuma conquista foi apagada.
- **D-M03-08, desligado vale 0,85 da direção no ar.** O número é meu e está aberto para vocês. O bônus do Mk1 fica suspenso e volta ao ligar.
- **D-M03-09, os sons candidatos são feitos por cálculo, no repositório.** Sem gravação, biblioteca, gerador pago ou upload. O jogo só troca depois da escuta e da autorização de vocês.
- **D-M03-10, colado atrás de uma coluna a câmera não se mexe.** Aproximar poria a tela na nuca do avatar; aparece o contorno dele.

### MASTER HANDOFF 03, S00 (31/12/2026)
Escolhas técnicas do executor, sem mudar planta, regra ou identidade.
- **D-M03-01, as nuvens do Instituto são uma malha só, sem colisão.** Partículas pesariam mais e sumiriam em gráfico baixo. Quem cai continua caindo.
- **D-M03-02, o que emite luz não leva textura.** O motor escurece uma peça com as duas coisas. A cor vem da própria malha.
- **D-M03-03, o limite de peso por bairro fica.** As nuvens é que emagreceram para caber.
- **D-M03-04, o engasgo de 2 s da entrada é do cliente de teste do Studio.** Um lugar vazio tem o mesmo. Volta a ser medido no jogo publicado.

### GT-RESET-03, Ilha Viva (31/12/2026)
Escolhas técnicas do executor dentro do documento e das pranchas da GT-RESET-03. O que é produto está em [perguntas em aberto](development/OPEN_DESIGN_QUESTIONS.md).
- **D-RESET03-01, três massas com cinco ligações largas.** Responde ao pedido da prancha sem cortar os caminhos a pé de que bairros e contratos dependem.
- **D-RESET03-02, o treino é desenhado só no computador de quem treina.** O servidor guarda qual prova foi preparada e a regra; as peças não têm colisão nem sombra. Alternativa descartada: anéis no mapa, que todos veriam.
- **D-RESET03-03, o Pulso usa o campo pessoal que já existe.** Mesma regra de gravidade do Instituto, sem segundo relógio. Conta quem firmou âncora, nunca quem só estava perto.
- **D-RESET03-04, descoberta vira registro, não prêmio.** O servidor anota ao ver o avatar no lugar, no perfil que já existe. Nenhum crédito ou força foi inventado.
- **D-RESET03-05, a galeria fica sob a praça alta.** É onde todos passam, e a rocha dá altura para o vão.
- **D-RESET03-06, aliviar o que está longe, não o que está perto.** Copas, casas e penhascos distantes ganharam formas mais simples; nada some em gráfico baixo.
- **D-RESET03-07, no teto o comando segue a tela.** A câmera não gira com o avatar, então direita é a direita de quem olha.

### GT-RESET-02, fidelidade visual (31/12/2026)
Escolhas técnicas do executor dentro das pranchas e dos contratos do atlas. Onde a prancha e o jogo diferem, a diferença está no [QA](development/qa/GT-RESET-02-QA.md).
- **D-RESET02-01, a planta inteira mudou de meia-lua para anel.** As pranchas põem o Coração no meio, e a planta anterior não permitia. Alternativa descartada: só trocar os modelos na planta antiga.
- **D-RESET02-02, um anel contínuo, e não três massas separadas.** Mantém todos os bairros ligados a pé. Vai como pergunta aos criadores.
- **D-RESET02-03, modelos por script do Blender, versionados como texto.** Qualquer peça se refaz e se corrige sem abrir programa. Nada depende de upload ou de ID do Roblox.
- **D-RESET02-04, o céu viaja dentro do lugar.** Seis faces próprias, desempacotadas aos poucos. Alternativa descartada: enviar imagens ao Roblox, que exige autorização.
- **D-RESET02-05, a câmara do Instituto tem precedência sobre a cúpula da prancha regional.** Por dentro é aberta, com nervuras e vidro por onde se vê o céu; por fora mostra a cúpula verde-água.
- **D-RESET02-06, as provas ficaram, o espaço mudou.** Mesmo campo pessoal e mesma autoridade do servidor. Só trajetórias, marcas e tempos de medalha foram refeitos.
- **D-RESET02-07, o que está longe nunca some.** A forma distante guarda a silhueta em todos os níveis gráficos; o que diminui é o detalhe de perto.
- **D-RESET02-08, pisos grandes seguram a câmera.** Decks, galerias e terraços entraram na mesma regra das paredes.

### GT-RESET-01, Gravity First (31/12/2026)
Escolhas técnicas do executor dentro de D-RESET-01 e D-PLAY-04 a 11, para os criadores reverem. O que é escolha de produto foi para [perguntas em aberto](development/OPEN_DESIGN_QUESTIONS.md).
- **D-RESET01-01, a ilha sai de um único arquivo de planta.** `isle.json` descreve costa, alturas, praças, ruas e monumentos; o gerador do projeto faz chão, casas, colisão, mapa e caminhos a partir dele. Mudar uma rua refaz tudo de forma coerente. O Blender não foi necessário.
- **D-RESET01-02, Downtown e The Divide ficam fora deste arquivo.** O despacho pede uma ilha inteira. O código pergunta o que existe no mapa, em vez de supor; os planos antigos estão em `art/legacy`.
- **D-RESET01-03, os nomes internos dos bairros continuam.** Assim contas, contratos e licenças antigas seguem valendo com o mapa novo.
- **D-RESET01-04, treino por campo pessoal, sem segundo relógio.** Cada avatar tem uma única gravidade em vigor, decidida pelo servidor: a da câmara, se estiver nela; a da cidade, se não.
- **D-RESET01-05, a primeira praça espera pelo novato.** Até a primeira subida e o dash, a gravidade da cidade não o puxa naquela praça. Alternativa descartada: deixar alguém sem gancho ser levado para o céu aos 20 segundos de jogo.
- **D-RESET01-06, ferramenta conquistada tem marca própria.** Reordenar ou mudar os passos no futuro não tira o gancho de ninguém. Quem já entregava encomendas mantém dash e gancho.
- **D-RESET01-07, o índice só cresce com feitos, com teto por tipo.** Repetir a mesma criatura para de contar depois da quinta.
- **D-RESET01-08, prontidão pelo pior resultado, com 20 % de folga.** Compara cada pessoa e o trabalho conjunto; nunca soma índices, e nunca tranca a porta. O guardião muda de vida conforme o tamanho da equipe.
- **D-RESET01-09, criatura de pedra, e não animal.** Avisa, salta em linha reta e fica aberta. Nunca derruba um novato de vez.
- **D-RESET01-10, as aves são de cada computador.** Só enfeitam: não têm colisão nem regra. Sobem antes da virada para ensinar a olhar o céu.
- **D-RESET01-11, a falha da economia fica visível.** O teste que compara o pagamento por minuto falha com as distâncias novas. Nem o teste nem os preços foram mexidos.

### GT-B02 / T2.A-X.1, Sensory Polish (30/12/2026)
Escolhas do executor dentro de D-ART-05 e D-SND-01, para os criadores reverem.
- **D-T2AX1-01, as peças saem do gerador do projeto, e não do Blender.** Ele já controla triângulos, cores, nomes e distância, e refaz a cidade em um minuto. O Blender continua disponível para uma peça que peça escultura.
- **D-T2AX1-02, relevo só em alta e média.** Os mapas de relevo são montados no computador de quem joga, sem enviar nada ao Roblox. A qualidade baixa usa o material simples.
- **D-T2AX1-03, o cinto é de todos e grátis.** Mostra o Grip que já existia, com a mesma tecla. Não muda alcance, força nem regra. O equipamento comprado muda só a aparência do cinto, além do efeito que já tinha.
- **D-T2AX1-04, o som positivo espera o servidor.** A mão se mexe na hora; o clique toca com a confirmação, cerca de 0,1 s depois. Uma recusa é só um toque de tecido, com intervalo mínimo.
- **D-T2AX1-05, som provisório feito com o que o Roblox já traz.** Alternativa descartada: silêncio até haver gravação. Assim dá para julgar ritmo, volume e distância antes de gastar créditos.
- **D-T2AX1-06, conversas só perto, com legenda, e nunca mais de duas vozes juntas.** São decididas no computador de cada um: dois jogadores não ouvem a mesma fala.
- **D-T2AX1-07, a música cala nas cenas e abaixa nos avisos.** São duas peças: uma para a cidade e outra para quando a gravidade puxa e a pessoa está ao ar livre.
- **D-T2AX1-08, ao entrar, primeiro o que se vê.** A praça sobe antes; a rocha de baixo, o dirigível e o relevo das paredes vêm em seguida. O limite de 25 MB até a primeira praça continua o mesmo.
