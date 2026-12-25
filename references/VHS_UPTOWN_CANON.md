# UPtown — Referência primária das quatro fitas (VHS canon v1.0)

**Origem:** quatro vídeos da série original UPtown da MISTERS Studio, fornecidos pelos criadores em 2026-12-25. São ficção/visualização de conceito, não gravações de gameplay Roblox nem assets 3D prontos. Seleção de 12 fotogramas a 720×1280, sem recriação generativa, para comunicar o universo aos executores. O timecode abaixo é do arquivo MP4, não relógio VHS diegético. Análise de quadros; áudio dos filmes não foi avaliado. Não exportar personagens/acessórios de terceiros nem reutilizar música/áudio sem autorização. O repositório é público: somente a seleção visual de produção, sem copiar os quatro MP4 completos.

## Hierarquia das referências
1. Para UPtown e objetos mostrados nas fitas, estes frames são a primeira fonte de linguagem estética/cultural e de função visível.
2. As nove pranchas REF-001–009 complementam com vistas, design de objetos não exibidos, Downtown e futuro. Não substituir o universo das fitas por steampunk genérico/fotorrealismo humano. Em conflito: preservar identidade do filme, adaptar escala, silhueta, colisão, legibilidade e desempenho ao jogo.
3. Para comportamento implementado, prevalecem GDD, sistemas e quality gates. Cenas cinematográficas não definem APIs/física, duração real, cronologia final, fórmulas, preço ou features aprovadas. A cidade deve ser mais explorável, não tentar igualar cada frame/offline render.
4. Cada tarefa abre de fato o still e a prancha exata; use o ID VHS-XX[A-C] e timecode (cada arquivo é uma imagem única, sem quadrantes).

## Catálogo de fotogramas
### VHS-01A — Corrente, mosquetão e anel de mesa
Fita 1, ~0:00 · [abrir imagem](vhs-stills/VHS-01A-table-anchor-ring.png)

![Corrente, mosquetão e anel de mesa](vhs-stills/VHS-01A-table-anchor-ring.png)

**Uso:** GT-002: ferragem de âncora, anel, corrente curta/clip; GT-006: objetos cotidianos protegidos.

### VHS-01B — Rua de mercado, redes, relógios, corrimãos e toldos
Fita 1, ~0:06 · [abrir imagem](vhs-stills/VHS-01B-market-safety-street.png)

![Rua de mercado, redes, relógios, corrimãos e toldos](vhs-stills/VHS-01B-market-safety-street.png)

**Uso:** GT-003/006: composição da rua, anéis/corrimãos contínuos, rede vazada, relógios, toldos, comércio. Não fazer mapa inteiro no GT-002.

### VHS-01C — Avatar suspenso segurando corrimão durante UP
Fita 1, ~0:31 · [abrir imagem](vhs-stills/VHS-01C-rail-hold-in-up.png)

![Avatar suspenso segurando corrimão durante UP](vhs-stills/VHS-01C-rail-hold-in-up.png)

**Uso:** GT-002: pose, cabo/ligação e feedback de ancoragem, preservar hitbox e câmera estável; não simular ragdoll do filme.

### VHS-02A — Caixa ROOF 7 UPPER DISTRICT na esteira
Fita 2, ~0:00 · [abrir imagem](vhs-stills/VHS-02A-roof-7-dispatch.png)

![Caixa ROOF 7 UPPER DISTRICT na esteira](vhs-stills/VHS-02A-roof-7-dispatch.png)

**Uso:** GT-002: caixa Roof 7, etiqueta grande, esteira/bancada curta, madeira, latão e pintura verde. É referência primária da primeira encomenda.

### VHS-02B — Caixa junto à rede e ferramenta de recuperação
Fita 2, ~0:28 · [abrir imagem](vhs-stills/VHS-02B-cargo-caught-by-net.png)

![Caixa junto à rede e ferramenta de recuperação](vhs-stills/VHS-02B-cargo-caught-by-net.png)

**Uso:** GT-007/009: recuperar mercadoria retida pela rede usando equipamento validado; GT-002 apenas dummy já existente se possível, sem missão/payout novo.

### VHS-02C — Caixa travada no suporte e sinal LOCKED
Fita 2, ~0:42 · [abrir imagem](vhs-stills/VHS-02C-cargo-locked.png)

![Caixa travada no suporte e sinal LOCKED](vhs-stills/VHS-02C-cargo-locked.png)

**Uso:** GT-002: suporte/clip com estados legíveis OPEN/LOCKED, sinal visual e caixa anexa. Pickup validado = trava segura, sem exigir novo passo obrigatório.

### VHS-03A — Placa física de retorno e trabalhador com uniforme e capacete
Fita 3, ~0:13 · [abrir imagem](vhs-stills/VHS-03A-return-countdown-worker.png)

![Placa física de retorno e trabalhador com uniforme e capacete](vhs-stills/VHS-03A-return-countdown-worker.png)

**Uso:** GT-002: placa diegética de fase/retorno ligada ao relógio server atual; GT-003/006 uniforme de trabalhador original, figuras de escala.

### VHS-03B — Cliente de Roof 7, balcão e placa CLIP IN
Fita 3, ~0:40 · [abrir imagem](vhs-stills/VHS-03B-roof-7-delivery-counter.png)

![Cliente de Roof 7, balcão e placa CLIP IN](vhs-stills/VHS-03B-roof-7-delivery-counter.png)

**Uso:** GT-002: balcão de Roof 7 — Upper Dock, etiqueta de destino, plaquinha CLIP IN e materiais; GT-003/006 comerciantes e mercado.

### VHS-03C — Vista elevada da cidade vertical, telhas, tijolos, colinas e luz dourada
Fita 3, ~0:53 · [abrir imagem](vhs-stills/VHS-03C-city-skyline.png)

![Vista elevada da cidade vertical, telhas, tijolos, colinas e luz dourada](vhs-stills/VHS-03C-city-skyline.png)

**Uso:** GT-003/006/008: atração vertical, skyline, atmosfera, vistas de longo alcance com geometria barata no fundo. Não gerar cidade completa no GT-002.

### VHS-04A — Café, fachada, letreiros, toldos, morador e roupa de tecido
Fita 4, ~0:00 · [abrir imagem](vhs-stills/VHS-04A-market-cafe.png)

![Café, fachada, letreiros, toldos, morador e roupa de tecido](vhs-stills/VHS-04A-market-cafe.png)

**Uso:** GT-003/006: mercado/café, roupas, tecido e luz, objetos domésticos protegidos, variedade de civis.

### VHS-04B — Torre de rotas e lifts, relógio, placas, sinalização e guinchos
Fita 4, ~0:41 · [abrir imagem](vhs-stills/VHS-04B-vertical-clock-lifts.png)

![Torre de rotas e lifts, relógio, placas, sinalização e guinchos](vhs-stills/VHS-04B-vertical-clock-lifts.png)

**Uso:** GT-003/006: grande landmark relógio e sinalização; GT-008/009: elevadores, cabos, guinchos, infraestrutura de entrega. Nenhum veículo no GT-002.

### VHS-04C — Gancho de visitante, suporte e mão do avatar
Fita 4, ~1:06 · [abrir imagem](vhs-stills/VHS-04C-visitor-anchor-hook.png)

![Gancho de visitante, suporte e mão do avatar](vhs-stills/VHS-04C-visitor-anchor-hook.png)

**Uso:** GT-002: gancho inicial gratuito visual sobre mecânica existente; GT-003/012: empréstimo de visitante e orientação narrativa.


## Análise das quatro fitas (ordem narrativa pelo relógio e continuidade)
- **Fita 1, 52,8 s — 14 out 1996 na fita:** 00:00 corrente/anel na mesa, 00:06 rua de mercado protegida; 00:18 moradora aconselha segurar corrimão, 00:25–31 protagonista perde apoio mas consegue segurar-se; objetos/rede acima (00:37–50). Uma cidade normal, já adaptada ao fenômeno; tutorial com gesto e feedback, não texto longo. O ângulo/horizonte do filme não é câmera de gameplay.
- **Fita 2, 60 s — 15 out:** 00:00 caixa na esteira com etiqueta ROOF 7 / UPPER DISTRICT; 00:07–14 despachante/mecânica, placa de recuperação, conferir clip; 00:28 caixa acima no teto/rede enquanto protagonista usa ferramenta; 00:35–43 recuperação e LOCKED; 00:57 olha estrutura vertical. A base do pickup e segurança já aparece na ficção. Mecânica de perder carga no MVP é excluída, não simular drop livre agora.
- **Fita 3, 60 s — continuidade de 15 out:** 00:00 estrutura do lift, 00:13 placa GRAVITY RETURNS IN 08 SECONDS + trabalhador; 00:20 mecanismo LOCKED; 00:33–40 entrega em Roof 7 e placa CLIP IN; 00:53 panorama da cidade em camadas com paisagem/montanhas. O prêmio é contextual: chegar de fato a um lugar e conhecer um cliente, além dos Credits. Não teleportar o jogador nem copiar escala literal do render.
- **Fita 4, 75 s — 16 out:** 00:00 café e morador, 00:16–33 diálogo e trava; 00:41 relógio, contador de fase, lista de entregas, lifts e guinchos no cenário; 00:58 retorno à vida normal, 01:06 gancho de visitante na bancada. A gravidade deve afetar a rotina cotidiana e a cultura, não só o avatar. A data VHS não fixa a cronologia definitiva do RPG; as fases continuam 60/60 experimentais.

## Tradução em sistemas por gate
| Gate | Elemento da fita | Traduzir em gameplay / arte | Não antecipar |
|---|---|---|---|
| GT-002 | F2 caixa Roof 7 + clip OPEN/LOCKED, F3 balcão e placa, F1/4 gancho | Nome provisório Roof 7 — Upper Dock, caixa etiquetada, banco de despacho com pequena esteira decorativa, clip visível e pickup validado, feedback E ancorar + cabo, contador diegético sincronizado ao HUD; três rotas já definidas | física de caixa solta, NPCs de diálogo complexo, lift, cidade completa |
| GT-003 | F1B, F3C, F4A/B | Old Uptown com rua curta de mercado, anéis, toldos, áreas protegidas, landmark relógio, residentes; Downtown com soluções próprias de segurança/sucata, não cópia recolorida | mapa imenso, todos os elevadores, cenas complexas |
| GT-006 | todas | Kit modular de fachada/telhado/toldo/rail/rede, guinchos decorativos, sinalização, iluminação, materiais e roupas originais; uma rua hero em qualidade de RPG, comparar screenshots in-game com as fitas | efeito cinematic VHS permanente, foto como textura/modelo, milhões de partes |
| GT-007/009 | F2B caixa na rede e gancho | missões opcionais de recuperação/co-op, posse validada, rede como ponto de resgate e equipamento de alcance/proteção (design e testes futuros), não perda irreversível | não cobrar resgate nem punir com perda de compras; não ativar antes das dependências |
| GT-008 | F2/3/4 torre/lifts e vista | máquinas de transporte, rotas físicas, estações e licenças/altitude; novos distritos visíveis do nível atual | teleporte como travessia comum; não fazer veículos antes de QA |
| GT-012 | narrador, residente, despachante e visitante | colecionáveis/capítulos, narrativa ambiental e tutorial por NPC; usar a própria história como lore | não reproduzir VHS overlay na câmera padrão, não exigir assistir fita para avançar |

## Regra central: uma civilização que vive com a gravidade
Cada área habitada deve explicar como lida com UP: anel onde apoia mãos/cintura, ponto de clip para itens, redes de segurança onde existe abertura, caminhos DOWN e UP, placas/relógios sincronizados, zonas protegidas e pessoas que agem de forma plausível. Não colocar corrimão ou relógio aleatório sem significado. Separar props decorativos fixos de interativos; apenas pequena seleção de objetos tem simulação real. Fundo pode usar movimento simples e efeitos cosméticos locais, sem simular milhares de NPCs/objetos e sem usar efeitos como fonte de verdade.

### Escala e legibilidade
- Silhueta macro: torres/rotas verticais, telhados, montanhas/abismo e marcos reconhecíveis; vista sugere cidades futuras.
- Forma média: módulos de tijolo, metal pintado verde escuro, latão/cobre, creme/laranja de segurança, toldo verde/creme, esteira e bancada; módulos repetíveis com variantes.
- Detalhe seletivo: tecido, costura, ripas, fixação, acabamento, sinais úteis, luz dourada e contraste; não render offline em runtime nem adotar close-up de rosto como padrão de câmera.
- Câmera 3ª pessoa/horizonte normal; redes de segurança devem ser vazadas/legíveis, sem tela full-screen, sem remover limites; testado com caixa e mobile.
- Estado das placas de fase/LOCKED deve vir do serviço de fase/posse do jogo, nunca ser decoração enganosa; rótulo e ícone além da cor. VHS, tremor, profundidade de campo e efeitos cinematográficos somente em material de história/marketing opcional, não UI permanente.

## Reuso real de material da produção das fitas (auditoria a fazer por Claude)
O repositório guisamoia1-ui/guia-criacao-videos foi inspecionado: contém guia e estrutura/template de biblioteca, não encontramos arquivos de cena/modelagem de UPtown na branch padrão. Não se presume acesso aos arquivos originais locais do executor. Antes de remodelar os props, procure no workspace autorizado onde produziu as fitas por cena, malhas, geradores/scripts, materiais/texturas próprios e permissões/licenças. Inventário: asset, origem/caminho real, direito de uso, formato, escala/pivô/rig, colisão, custo e status REUSE/ADAPT/REBUILD/NOT FOUND. Se existir modelo original, reaproveitar geometria/texturas permitidas após simplificar e testar escala, rig e materiais no Roblox; modelos destinados ao render podem exigir refazer topologia/colisão/atlas. Se só houver MP4, os fotogramas fornecidos são referência para construir modelos originais; não alegar que o vídeo contém malha 3D recuperável. Não importar acessórios protegidos, música do filme, nem mexer no projeto de vídeos sem autorização.

## Entrega visual mínima no GT-002 (sem ampliar gate)
Aproveitar os mesmos poucos props já previstos: caixa ROOF 7 / UPPER DISTRICT com cinta/clip aparente e estado LOCKED; placa de destino e balcão verde/latão/madeira com faixa/esteira curta decorativa; pequeno corrimão/anel e cabo funcional aos IDs existentes; placa física de fase em despacho/doca ligada ao snapshot existente. Rota térrea + Upper Dock + retorno DOWN permanecem. Não exigir cenário final antes de validar delivery. Se o asset não puder ser modelado/validado, declarar graybox temporário e registrar pendência de produção, sem transformar o milestone em loop de refino. Enviar screenshots no mesmo ângulo dos stills relevantes, mais vídeo real e QA, sem chamar render conceitual de gameplay.
