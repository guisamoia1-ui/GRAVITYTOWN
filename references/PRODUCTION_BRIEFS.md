# Briefs visuais executáveis — GRAVITYTOWN

## Regras gerais
A meta não é "realismo humano": é **ambiente e objetos com materiais, iluminação e construção de RPG premium**, preservando a silhueta blocada de Roblox e a jogabilidade. Leitura de forma a distância > microdetalhes; qualidade cinematográfica em áreas importantes > poluir tudo. 
Paletas direcionais e não cores fixas: UPtown verde floresta esmaltado, creme, tijolo, latão, madeira; Downtown ferro escurecido, cobre oxidado, marrom, âmbar, vermelho contido; The Divide combina culturas. Usar metal gasto, bordas polidas pelo uso, parafusos coerentes, alças/encaixes, desgaste localizado, não sujeira aleatória. Em ambos há luz suficiente, pessoas comuns e economia. 
As imagens têm looks de render; adaptar iluminação Roblox e materiais/geo no dispositivo real, não prometer reprodução pixel a pixel. Utilizar materiais e mapas licenciados/originais; sem modelos ou música de franquias.

## A. Arquitetura e modular kit
Refs REF-001 A–D, REF-002 A–D, REF-003 A/D, REF-008 A–C.
- UPtown: módulo fachada de tijolo (base/friso/janelas/porta), cobertura verde ou creme, telhado com beiral, escadas/ponte, corrimão reforçado/anéis, varandas, redes de proteção, praça com relógio, comércio e central. Reutilizar kit com variações inteligentes sem aparência repetitiva. Elementos grande/médio/pequeno; usar sinalização legível só quando útil.
- Downtown: módulos aço recuperado, rocha, passarelas reforçadas, escadas, grades, ferragens, trilhos, tubulação, placas, guinchos, tecido e oficina. Muitas camadas visíveis com zonas de luz; não labirinto escuro.
- The Divide: rota de travessia legível, neutralidade visual, saída em ambos sentidos. Não abrir região PvP por acidente.
- Escala: validar caminho com avatar padrão, espaço para câmera e cargo, âncoras identificáveis e conectadas, colisões simplificadas. Priorizar vista e landmark antes de decorar. Produzir um módulo com variantes em batch coerente; não colocar milhares de corpos físicos.
- Entregáveis: blockout aprovado de rotas; kit modular, vistas e referências, materiais, pivôs, colisão, LOD/streaming, IDs de gameplay, screenshots frontais e visão aérea/vertical, performance no Studio.

## B. Trading posts e encomendas
Refs REF-001 D (central oficial), REF-002 D (oficina clandestina), REF-005 A–D (cargas), REF-008 A (segurança).
- Caixas comuns: 3 silhuetas/tamanhos relativos, ripas de madeira, cantoneira, cintas, etiqueta de rota, pega e ponto de recuperação; não inventar tamanho fixo em centímetros. Usar avatar de referência e mecânica de carry.
- Carga frágil: recipiente transparente protegido por aros, objeto interno legível; carga luxuosa: caixa de metal/latão, fecho, acabamento superior; carga pesada: caixa com armação e reforços; não usar apenas cores.
- Mochilas: tiers com capacidade visual coerente; básico couro/lona, intermediário armação, avançado slots seguros. Variantes oficiais x recuperadas. Distintos sem bloquear visão/câmera.
- Estação: entrada/pickup, esteira ou bancada, armário de carga, área de recuperação, relógio, ponto de entrega. Colliders simples e separado do visual; caixa visual não é estado de economia.
- Entregáveis por asset: vistas 3/4, lado/traseira quando vestível, encaixe no avatar, tags/pivô e estado (carregando/solto/seguro/danificado quando implementado), materiais, imagem de gameplay, teste sem clipping óbvio.

## C. Mobilidade / ferramentas
Refs REF-004 A–D, REF-009 D, REF-008 A/D.
- Grappling Hook = gancho de corda/cartucho mecânico FICTÍCIO. Silhueta original: carretel visível, boca/guia de corda, gancho reconhecível, pega. Não arma de fogo; construir somente visual e mecânica de jogo abstrata. Peças móveis separadas (carretel/gancho) e attachment de origem/fim para VFX; ajustar ao braço blocado.
- Gravity Boots = corpo de couro, placa de sola arredondada de ancoragem fictícia, latão e fivelas. Slot e rig compatíveis com avatar, sem clipping severo ao caminhar. Estado de ancoragem sinalizado suavemente.
- Gravity Core = módulo robusto com câmara/anéis, gauges analógicos, arnês e indicador discreto. Não desenhar hardware real funcional. Tradeoff potência/manobra é código, não deduzido da imagem.
- Controller = luva/pulseira com indicador de estado, controles analógicos, variantes por facção e upgrades legíveis na silhueta. Tier superior mantém identidade.
- Recuperação e paraquedas: montar conceito específico futuro antes de produção; inspirar forma em REF-006 D (lona/arnês), não declarar como já definido.
- Entregáveis: 3/4, lateral e traseira, comparação de escala no avatar; materiais/UV, pivô, socket/attachment, animações estados e testes de câmera/mobile.

## D. Locomoção / máquinas futuras
Refs REF-006 A–D, REF-003 B/C, REF-001 C/D, REF-002 C.
- Sky Lift: base/anel de docking, cesta rígida para carga, guincho, cabos e trava visual; espaço de entrada/saída, sem jogador preso. Mecânica/física determinada em task futura, não GT-001/002.
- Courier Airship: envelope de lona com cintas e painéis coerentes, cabine, cesta/slots de carga, amarração, propulsão estilizada; escala aprovada por capacidade e mapa. Versão pequena primeiro, não frota inteira.
- Black Rail: veículo ferroviário compacto de carga, frente utilitária, lanterna, cabine, grade, laterais e acoplamento; rota e segurança futuras, não trem implementado.
- Gravity Glider: lona dobrada, estrutura tubular, arnês e carga ancorada; desenho de estados aberto/fechado. Usar forças abstratas de jogo, limites e testes; não alegar física de voo real.
- Cada máquina exige brief dedicado, cap de física/replicação, rota de recuperação, interface enxuta. Render concept ≠ veículo jogável. Não colocar máquinas de expansão na vertical slice sem aprovação.

## E. Facções e personagens
Ref REF-007 A–D, REF-001 A/B, REF-002 B/D.
- Mesmas proporções blocadas e escala funcional de ambas facções. Realismo de tecido, pesponto, couro, metal, desgaste; rosto expressivo estilizado e olhos legíveis, sem humanos fotorrealistas. Jogador mantém avatar; uniformes e equipamentos vestíveis, NPCs originais de papéis claros.
- UP: uniforme legalizado verde/creme/latão, colete, cap, satchel. Veterano melhora materiais e detalhes, sem tamanho arbitrariamente maior.
- DOWN: tecido carvão, lenço vermelho, placas reaproveitadas, cintas, reparos, ferramentas modificadas. Civis variados, não todos idênticos, sem demonizar população.
- Produzir NPCs por ficha e variações: comerciante, despachante, mecânico, patrulha, mensageiro. Emblemas originais, não copiar símbolos de terceiros.
- Entregáveis: vistas frente/costas, 3/4, ação (carry/anchor/run), teste rig, acessórios não interferem na câmera, variação legível.

## F. Infraestrutura da gravidade e combate
Refs REF-008 A–D, REF-009 A–D, REF-004 A/B.
- Anel de âncora largo e legível em pontos marcados; corrimão, placa de fixação, rede/tela com colisão simplificada, zona de launch/docking e checkpoint com retorno. Destaque sutil e acessível além de cor. Separar meshes decorativas/interactive proxies. Testar cap, distância, LOS e recuperação.
- Quando UP ocorre, sinais visualizados; caixa solta pega rede, personagem preso visualmente (sem sugerir física real exata); horizonte não gira. VFX leve.
- Equipamento competitivo fictício: pulse gauntlet, tether loop, cargo shield. Não modelar arma de fogo real ou fornecer fabricação. Gameplay de empurrão/controle temporário/proteção exige validação servidor, imunidade, caps, regras PvE/PvP. REF-009 não autoriza implementação precoce.
- Progresso visual: básico → robusto → refinado, status e animação reconhecíveis, não gigante ou excesso de neon.

## G. HUD e sinalização
Refs REF-001 D (relógios analógicos), REF-008 A/B (placas/rotas e cor de segurança), REF-004/009 (dial), systems/PLAYER_EXPERIENCE.md. Direção: painel discreto com tipografia clara, iconografia de seta/carga/gancho, espaço para tempo/fase e objetivo sem esconder mundo. Não copiar interface existente; projeto de UI visual dedicado será adicionado quando houver build e layout real. Testar mobile, contraste, dimensões de toque, movimento reduzido e opção a sinais sonoros. 


## Build K — lote funcional de equipamento
Ler [prancha REF-K01](boards/REF-K01-uptown-equipment.png) e [brief de seis painéis](REF-K01-EQUIPMENT-BRIEF.md). Cada peça encaixe único e função real na [especificação K](../systems/GT-U06-PROGRESSION-AND-EQUIPMENT.md), R15 e fallback medido, não criar props genéricos ou publicar/importar terceiros.
