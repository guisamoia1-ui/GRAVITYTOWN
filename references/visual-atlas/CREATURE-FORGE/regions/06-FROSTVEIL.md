# Frostveil — Mundo Espelhado — Creature Forge
Status: **PRODUÇÃO ASSET-ONLY**. Dossier de modelagem e descoberta; não implementar arena/mapa. Este dossier e [05](../05-SIGNATURE-DISCOVERY-AND-REVEAL.md) prevalecem sobre texto ilustrativo das imagens. 
## Lei, escala e identidade
UP sustenta face inferior glacial; DOWN sustenta borda externa/recuperação. Trilhas cristalinas e câmera relativas à face.
H = altura real do avatar em studs a medir no laboratório. Dimensões H × largura/span × profundidade/comprimento são metas iniciais, não coordenadas, não valores de combate. Testar frente/perfil/costas/3⁄4 e escala no Roblox. 
## Beemote Glacial — gigante quadrúpede adaptado a geleira
ID `GT_B06_GLACIAL_BEHEMOTH`. Colossal, muita resistência futura sem números definidos. Dimensões **29H × 19H × 40H** (~145 × 95 × 200 studs se H=5 apenas para visualização). 
![Prancha anatômica Beemote Glacial](../boards/GT-CF-B06-GLACIAL-BEHEMOTH.jpg)
- **Anatomia:** Quatro patas gigantes com garras rombas, corpo robusto arqueado, cabeça baixa larga e dois chifres de bochecha curvos de gelo/placa (não mamute), dorso monumental em crista de geleira, cauda baixa grossa, placas facetas assimétricas e neve. Núcleo âmbar/cyan recuado sob esterno. Massa animal monstruosa e crível no gelo, não ave dourada ou humano.
- **Materiais/cores:** Gelo fosco #DEE8ED, azul glacial #3E79A9, cobalt escuro #234966, lavanda #A1B5D8, cyan #7ADBE9, âmbar #D9B46D. Camadas opacas e normal, transparência em poucas bordas, sem 1000 cristais soltos.
- **Rig e articulações:** Root/hip/spine 4/neck/head/jaw subtle; quatro pernas com 3 segmentos + foot/garras simplificadas, dois cheek horns rígidos, dorsal plates modular, tail 3, sternum plates/Core, crystal vent nodes. O eixo local da sola deve funcionar de cabeça para baixo no mundo.
- **Aparência dormante e montagem:** Massa glacial deitada em neve falsa, olhos abrem sob camada cosmética, ergue a cabeça/patas debaixo da neve, pulso visual eleva dummy/testador opt-in para mirante seguro num arco controlado sem dano, nunca real map agora. Encarar passivo.
- **Sockets e preparação de gameplay futuro:** SternumCore, IceCheek_L/R, Foot_1..4, BackCrest_1..3, BreathFrost, IceSeam, GlacialDust and safe anchor markers; one high-opacity weakpoint placeholder.
- **Clipes de teste:** Idle breath, walk, claw brace, charge telegraph pose, sweeps, plates open (core), stagger, collapse onto safe support, frost reefold. Preview on both underside and outside without global gravity change.
- **Arena futura:** F (terraço/face inferior próxima transição), campo UP e rota DOWN externamente, dois abrigos térmicos/retorno, reserva de corpo longo e torno do beemote. Não desenhar a ilha agora; validar local surface normal; preservar caminho público. Planície nevada com massa glacial do próprio asset deitada sob neve falsa, área de observação com plataforma receptora que não pertence ao boss, safe zone superior/inferior. Adaptar lançamento à UP/DOWN local; mapa futuro valida ambos.
- **Site de design FIXO proposto:** `GT_CF_B06_SLEEPING_GLACIER`. Não escolher coordenadas no mapa.
- **Aproximação:** 70–100 studs e volume de revelação seguro. **Duração alvo:** 10–14 s. Triggers por range + visão; jogador pode recuar. 
### Assinatura — O Glaciar Desperta
![Storyboard de introdução](../boards/GT-CF-A06-BENEATH-THE-SNOW.jpg)
1. 0–3 s — sob a neve, som abafado e rachadura cosmética mostram dois olhos. Neve sobe lentamente; são avisos antes do efeito.
2. 3–6 s — gelo se levanta, antebraços e cabeça rompem a camada decorativa de neve. Pulso gravitacional visível; no protótipo, dummy/jogador de teste com opt-in é levantado em arco CONTROLADO, sem dano, para plataforma segura. Quem não opta vê o mesmo espetáculo por fora.
3. 6–10 s — quadrúpede glacial emerge completo, neve desliza pelas placas, cauda/ombros se abrem; nenhum chão navegável muda.
4. 10–14 s — player de teste aterrissa de pé, beemote olha e respira; READY. Sem ataque enquanto ninguém engajar.
Plano de marketing/teste in-engine: O plano que revela a verdadeira escala ao elevar o avatar é a assinatura. A ascensão que usuário pediu não é ataque nem ragdoll, e só em zona explicitamente validada.
**Regra:** a criatura olha, respira e permanece passiva em READY; somente primeiro ataque voluntário válido de jogador elegível habilita luta (mock no laboratório). Index mock indica aptidão. Sem iniciar dano/HP/IA. O primeiro ataque não é um toque ou gancho. 
## Mini-bosses e fauna
![Prancha dos dois mini-bosses](../boards/GT-CF-M06-FROSTVEIL-FAUNA.jpg)
### Lobo Prismático
ID `GT_M06_PRISM_WOLF`, 1.7H × 1H × 3.5H (H × span × comprimento).
- Anatomia: Quadrúpede predador compacto, pelo sugerido por placas prismáticas foscas, parte inferior azul cobalto, crista assimétrica, olhos âmbar, corpo animal.
- Paleta: Branco frio, azul, lavanda e âmbar.
- Rig: root/spine 3, neck/head, 4 legs 3, tail 3, back crest
- Aparência dormante: Parece escultura parcialmente coberta de neve e gelo; neve se dissipa e lobo baixa ombros.
- **Microdescoberta própria:** Rastro aparente de cristais de gelo; camada se sacode, focinho aparece e lobo se levanta da neve com orelhas e cauda.
- Clipes: Walk, run, pounce, shake frost, crouch, rest.
- Preparar 2–5s de reveal, idle/olhar passivo e reset, volumes de aproximação e 360° de inspeção, demonstrar no lab. Não criar IA/rewards.

### Escavador da Geada
ID `GT_M06_FROST_BORER`, 1.6H × 1.8H × 2.8H (H × span × comprimento).
- Anatomia: Quadrúpede baixo semelhante a toupeira adaptada a gelo, membros anteriores largos tipo pá, cabeça compacta e placas sobrepostas.
- Paleta: Gelo azul e lavanda, juntas profundas.
- Rig: root, spine, head, 4 legs, forearm shovel joints, shell
- Aparência dormante: Gelo visual em placa dedicada se abre na superfície/underside; escavador emerge agarrando-se, nada de Terrain real mudando.
- **Microdescoberta própria:** Bolha glacial move-se debaixo da neve; garra abre a crosta falsa, corpo blindado emerge, bate a neve do casco e espera.
- Clipes: Dig pose, emerge, crawl, brace, tunnel retreat.
- Preparar 2–5s de reveal, idle/olhar passivo e reset, volumes de aproximação e 360° de inspeção, demonstrar no lab. Não criar IA/rewards.

## Pacote exigido
Para cada ID: fonte Blender reexecutável, silhouette e geo near/mid/far, UV/material, rig/pivôs, Dormant kit e mapeamento, Reveal/ReadyIdle/LookAt, Locomotion, TelegraphPreview, ActionPreview, Recovery e Reset, proxy colisor mínimo e sockets, site manifest, export offline compatível, renders + captura in-engine se disponível, medidas em H/studs/tris/draw/recursos, status READY-FOR-REVIEW ou BLOQUEADO com logs reais. 
Referências obrigatórias [MASTER](../PROMPT-MASTER-CREATURE-FORGE.md), [ART RIG](../01-ART-RIG-EXPORT-CONTRACT.md), [SPAWN](../02-SPAWN-AWAKENING-ARENA-CONTRACT.md), [QA](../04-QUALITY-GATE.md), [ENTRADAS ASSINATURA](../05-SIGNATURE-DISCOVERY-AND-REVEAL.md). 
