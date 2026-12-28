# GRAVITYTOWN — UPTOWN as a playable metropolis
**26/12/2026 | direção dos criadores: mundo RPG gigantesco, explorável e conectado.**  
A cidade de referência vista no horizonte não pode ser o produto final puramente cenográfico. Esta orientação complementa D-034 e o [masterplan](UPTOWN_MASTERPLAN.md). Nomes internos de subzonas, quantidade de casas, dimensões, números de economia e layout abaixo são propostas de produção, não promessa fechada. Downtown preserva ambição equivalente, mas permanece bloqueado até U-GATE.

## 1. Diagnóstico da build C
[Comparativo B/C](../development/qa/gt004u/b-c.jpg) e [vista Roof 7](../development/qa/gt004u/shift-roof7.jpg): o entorno do quarteirão central passou de anéis repetitivos de casas para platôs com silhuetas variadas, torres de elevador, capital e neblina. Ainda é decoração (D-055, estado da C). Nico fala que a estrada ainda não abriu. Trata-se de um **quarteirão fundador**, não Old Uptown pronta, e muito menos Uptown completa.
- A qualidade visual da rua próxima (tijolo, pedra, ferro verde, vidros, latão e redes) é o padrão mínimo de identidade, não qualidade final. Ao longe, casas monótonas, arcos repetidos e vazios entre plataformas ainda parecem maquete. A escala final deve ser coerente com avatar, portas, ruas e deslocamento.
- Não basta aumentar os limites do céu, repetir casas, permitir pouso numa malha cenográfica, ou adicionar portais que escondam a travessia. Desenvolvimento futuro substitui/integra os proxies por terrenos reais com circulação, não duplica skyline e mapa.
- Não é obrigatório abrir o interior de toda residência: espaço doméstico privado pode ficar de porta fechada. Porém **todos os principais bairros planejados** devem ser alcançáveis nas rotas desbloqueadas, com ruas, praças, pontos de visita, fachadas bem resolvidas, uma seleção funcional de interiores (lojas, oficinas, estações, repartições e casas de clientes) e razões para voltar. Um prédio distante fora do escopo pode ser um elemento ambiental claramente marcado, sem promessa falsa de interação.

## 2. Mapa macro e geografia
Diagrama topológico proposto, não planta em escala. Os bairros são partes de uma mesma metrópole em camadas e possuem extensão horizontal própria. Altitude em studs e distâncias finais resultam de envelope de voo/testes, não de multiplicação de coordenadas fictícias.

```text
                    THE ZENITH (expansão futura; não U-GATE)
                               ┆
                       SKY CAPITAL — civis, arquivos, entregas especiais
                          ╱                 ╲
             HANGING GARDENS ─────────── CLOUD HARBOR
                estufas e terraços      cais, armazéns e transporte
                       ╲                   ╱
                     UPPER DISTRICT / ROOFLINE
                ruas de telhado ─ casas ─ oficina ─ docas
                  ↑ janela UP   ↘ travessia coberta (bidirecional)
                     ROOF 7 / MIRANTE
                       ↑ UP   ↓ DOWN
                      OLD UPTOWN
          Clockgate Ward ─ mercado ─ central ─ futuros bairros residenciais
           ruas, casas de clientes, oficinas, estação e caminhos laterais
                       ┆ futuro The Divide / Downtown (fora da etapa)
```

**Hierarquia:** Uptown é a cidade; Old Uptown, Upper District, Hanging Gardens, Cloud Harbor e Sky Capital são cinco distritos grandes, cada um com sub-bairros/quadras e níveis. Clockgate atual é só o primeiro quarteirão de Old Uptown. Roof 7 é um ponto de transição, não fronteira definitiva da experiência. Não apresentar a capital branca decorativa da C como rua existente; corrigir a fala/sinalização do mapa conforme o distrito realmente abrir.
Cada distrito deve:
- Conter uma rota principal legível, uma alternativa significativa quando viável, conectividade para chegar/voltar em UP e DOWN e espaços laterais para exploração. Não obrigar esperar o ciclo sem nada a fazer; não teletransportar o core loop.
- Apresentar landmarks distintos, moradia/comércio, profissão dos habitantes e arquitetura de segurança visível (corrimãos, teto/zonas estáveis, redes, estações, aberturas).
- Ter passageiros/clientes/destinos originais com motivo para entrega; contratos locais, entre distritos e exploração de acordo com progressão. Diferenciar casa/loja de destino e a sua identidade. Não criar dezenas de NPCs decorativos sem propósito.
- Ter pelo menos uma área segura de chegada/saída, checkpoints e caminho de retorno de carga, mesmo se fase mudar no trajeto, latência, respawn ou um jogador entrar tarde.
- Permitir visita física ao distrito desbloqueado; progressão é licença/aptidão/reputação e equipamento, não compra real ou portal mágico. Não punir visitante com soft-lock ou força infinita.
 
## 3. Identidade de cada região (a desenvolver por gates)
| Lugar | Atmosfera/arquitetura | Motivo para ir |
|---|---|---|
| Old Uptown / Clockgate + bairros de moradores | rua histórica viva, ferro verde, tijolo, madeira, casas com varandas, mercado e oficinas; expandir lateralmente com vielas, pátios e residências | clientes locais, primeiros turnos, café de Mara, técnicos da torre, equipamentos, histórias e descanso |
| Upper District / Roofline | bairro residencial-comercial construído em terraços e telhados conectados; passarelas, docas, escadarias cobertas, oficinas de manutenção e janelas com vistas de baixo | primeira licença, rotas rápidas entre telhados, entregas porta a porta, peças e retorno de encomendas |
| Hanging Gardens | estufas, vegetação ancorada, canais e jardins por andares; moradias de jardineiros e pesquisadores | espécimes/entregas de cuidado, atalhos e exploração; fragilidade após sistema aprovado |
| Cloud Harbor | docas, armazéns, técnicos, edifícios de tripulação, guindastes e cabos; transporte com função no futuro | carga de longa distância, porto/coop/veículos quando implementados |
| Sky Capital | capital monumental, pedra clara e cobre, praças, arquivos, observatórios e casas civis, não só palácio | licenças avançadas, narrativa e entregas raras; destino longo da primeira campanha |
A fase final é ampla horizontal E verticalmente, com setores densos; qualidade de RPG realista-estilizado (materiais/arquitetura), própria da MISTERS e avatares Roblox, não cópia de outra IP. Evitar tudo com o mesmo prédio ou contraste de fundo/cartoon barato.

## 4. Da silhueta ao destino: pipeline de mundo
A cada novo bairro, manter uma tabela de correspondência de **ID estável** (`districtId`, `wardId`, `landmarkId`), altura, limites, conexão, estatuto (`HORIZON_ONLY`, `PLANNED`, `BLOCKOUT`, `PLAYABLE_LOCKED`, `PLAYABLE_OPEN`) e critério de acesso. Exemplo: Roofline visível = proxy distante associado a Upper; primeiro ward real progressivamente substitui o proxy angular correspondente. Os demais permanecem sinalizados como futuro, sem marcador de contrato para destino cenográfico. Não congelar posições da C como geografia final; mapear e ajustar a vista pela topologia aprovada.
- Prototipar conexões e envelope de voo antes da arte completa. Proteger limites/bounds e checkpoint contra saída involuntária, permitir rota UP e retorno DOWN, travessia pedonal coberta; não cortar caminho com reset.
- A geometria/sinais de segurança e contratos são obrigatórios no servidor e independem de LOD. O conteúdo visual detalhado só carrega onde necessário; LOD e culling mantêm a silhueta. Não fazer uma única malha gigante nem milhares de objetos por casa; agrupamento coerente, atlas/materiais compartilhados, spatial chunks/streaming e cache com orçamento medido; validar runtime EditableMesh, fallback e memória de dispositivo. Upload de assets próprios é opção futura só com autorização específica. Fallback simplificado garante legibilidade mas NÃO conta como aprovação visual.
- Projetar distrito carregável em setores com IDs e limites previsíveis, pré-carregamento da travessia, sem peça invisível/blocker por carga tardia, sem perda de carga quando quality muda. Planejar streaming com atenção à autoridade de servidor e proxies locais do pipeline atual; testar antes de adotar.
- Preferir um mapa contínuo/sessão para a cidade com relógio sincronizado e sem teleportes arbitrários. Se o limite técnico exigir segmentação futura, documentar alternativas e provar consistência de localização, relógio, carga e progressão antes de mudança fundamental; não presumir possibilidade ilimitada de um único servidor.

## 5. Gate de escala
A medida de "grande" é área utilizável, diversidade e deslocamento significativo, não número de casinhas ou studs vazios. Para cada expansão, gravar mapa superior anotado, tempo de travessia real, alternativas, destino/cliente com entrada física, retorno seguro e vistas comparáveis. Hipóteses GT-U02.A: 30–90 s de rota entre pontos úteis, sem contar espera, bairro com 1 via central + 2 travessas/pátio + 1 ligação em altura; selecionar 2 interiores acessíveis de função distinta e pelo menos 3 endereços reais de cliente, 2–3 contratos incrementais sem economia inflacionada. Ajustar por playtest, não quota final de cidade. Depois produzir wards adicionais, não concluir Upper District por completar a primeira travessia.
**Não saltar a fase técnica:** prova mobile/rede real consentida + QA C e GT005 save seguro precedem GT-U02.A jogável. Enquanto aguarda acesso, planejar map/layout/asset budget e implementação de persistência em ambiente local/isolado sem tocar dados reais. As fases não são obstáculos cosméticos: corrigir P0/P1 relevantes, G02/G04 instáveis, HUD, fallback e orçamento, registrar NOT RUN quando não executado. Conversão real de skyline por etapas GT-U02–U05 e validação U-GATE. Depois Downtown. Ver [GT005](../prompts/GT-005-PERSISTENCE-WORLD-PREFLIGHT.md) e [GT-U02.A](../prompts/GT-U02A-ROOFLINE-TRAVERSAL.md).

## 6. Referências de produção
Abrir imagens reais: REF-U01 (panorama), REF-001 A/B/C/D (arquitetura urbana, ruas e telhados), REF-003 A (macro geografia), REF-006 A/B (infraestrutura futura, não dar controle de veículo agora), REF-008 A/B/D (âncoras/lançamento, cobertura/segurança). IDs/arquivos em [catálogo](../references/REFERENCE_CATALOG.md). Fitas originais VHS-03A/B/C, VHS-04A/B/C conforme [canon](../references/VHS_UPTOWN_CANON.md); usar previews e assets HighQuarter/TerraceCity/HighBridges/LookoutBalcony/Roof7Shop/Roof7Dock/NorthWalkway/HouseKit/WindowKit se realmente compatíveis, conferir catálogo/ADAPT. Capturas B/C mostram problema e baseline, não são concept aprovado final. Antes de modelar região, abrir as referências e preparar planta anotada + 3 vistas (chegada, rua, vertical) com linguagem de materiais; não copiar jogos/animes. 
