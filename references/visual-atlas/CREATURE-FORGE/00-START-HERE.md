# GRAVITYTOWN · CREATURE FORGE — personagens, fauna, mini-boss e titãs
**Despacho do criador, 01/01/2027. Branch exclusiva de DIREÇÃO DE MODELAGEM EM PARALELO.** Não inicia S07, não aprova S06.1, não modifica mapa, combates, progressão, build ou assets existentes da candidata. Não usar esta branch como base do runtime.

O criador deseja começar já a modelagem num segundo Claude Code, enquanto outro executor reforma a Ilha 1. Foco: monstros colossais originais, anatomia e rigs legíveis, modelos pequenos com identidade regional, estados DORMANT e EMERGE capazes de formar parte convincente do ambiente e despertar; ponto fixo de spawn futuramente determinado por ilha. A referência de escala é o sentimento de um protagonista pequeno diante de monstros monumentais (sem copiar criaturas, personagens, combate ou assets de jogos existentes). A execução é **asset-only** em ambiente de teste isolado.

## Ordem de leitura
- [Big Prompt único de modelagem](PROMPT-MASTER-CREATURE-FORGE.md)
- [Catálogo / índice de pranchas](00-ROSTER-AND-VISUAL-INDEX.md)
- [Padrão técnico de rig, exportação, escala e LOD](01-ART-RIG-EXPORT-CONTRACT.md)
- [Despertar, spawn fixo e interface com futura arena](02-SPAWN-AWAKENING-ARENA-CONTRACT.md)
- [Registro de assets e dimensões H](03-CREATURE-REGISTRY.json)
- [Checklist e handoff](04-QUALITY-GATE.md)
- Abrir cada dossier em regions e pranchas em boards em resolução completa.

Escopo core: 6 bosses colossais e 12 mini-bosses/fauna de combate (18 conceitos, alguns já têm direção/modelo em andamento: adotar e não duplicar). Downtown: 1 colossal e 2 minis em **conceito**, produção opcional após aprovação/ordem específica; Meridian continua opcional sem boss confirmado. Nenhuma região é liberada por estes arquivos.

## Atualização: entradas assinatura (prioridade do criador)
Leia também [05 — Signature Discovery / Reveal](05-SIGNATURE-DISCOVERY-AND-REVEAL.md), seis pranchas cinematográficas A01–A06 e os dossiers. A descoberta por range **não ativa combate**: o colossal olha e aguarda primeiro ataque válido. A Ilha 1 tem colossal opcional, sem obrigar iniciante. Modelo + animação Roblox em harness isolado agora, mapa depois.

[Catálogo completo por criatura e links para TODAS as pranchas](00-ROSTER-AND-VISUAL-INDEX.md).

## Novas decisões de direção — organização espacial e gameplay gravitacional
- [06 — Geografia de descoberta das ilhas](06-ISLAND-DISCOVERY-ZONING.md): civilização inserida em geografia artística explorável, territórios de transição e descoberta, sítio colossal separado, mapa da Ilha 1 validado antes de implantar boss. Não alterar candidata S06.1.
- [07 — Câmera relativa à gravidade](07-GRAVITY-RELATIVE-CAMERA.md): câmera gira e avatar estabilizado permanece ereto em relação à própria gravidade, input local e testes. Protótipo posterior controlado, não acrescentar runtime ao Creature Forge.
