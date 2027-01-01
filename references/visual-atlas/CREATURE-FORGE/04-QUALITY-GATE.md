# Checklist de aceite de modelagem — não é QA de mapa ou boss final
Preencher por ID com PASS/PARTIAL/BLOCKED/NOT RUN, links exatos. Todos os seis colossais, 12 mini direções, modelos existentes compatíveis adotados; Downtown 3 conceitos opcionais, Meridian sem modelar.
| Gate | Provas |
|---|---|
| Silhueta e escala | 360 graus + front/side/rear + 3/4, avatar real H, bounds, diferenças entre monstros; modelo não é reskin/bola/caixa. |
| Anatomia | Limb count e materiais coerentes, pivôs e joints reais, pose neutral, movimento sem interpenetração crítica; distinguir rig parts e LOD. |
| Identidade | Material/folha/casco/ice conforme dossiê, arte original, sem IP/asset externo. |
| Despertar | DORMANT props que parecem ambiente, correspondência de módulos; clipe OMEN/EMERGE/READY, sem pop grosso nem teleporte, marcador ready, cena de teste e fallback de efeitos. |
| Animações | idle/locomotion/turn/telegraph/preview action/recover/core-open/stagger/return; pesados, contatos e normal de superfície, não dano real. |
| Escala técnica | extents H reais e studs, swept bounds, socket table, Blender-to-Roblox axes confirmados, rig/LOD; não usar números impressos pela imagem. |
| Export | .blend / .py, texturas originais, source manifest/repro command, meshes high/mid/far, .gtb/FBX conforme pipeline, testar realmente no lab separado; se offline só, não dizer Roblox import PASS. |
| Performance | Contagem de tris/materiais/bones/draws/parts, LOD/culling prova em lab, HIGH/FAST mesmo modelo/presença; memória, frame time, dispositivos e limites; mobile não testado = NOT RUN. |
| Handoff | Lista de IDs/dimensões medidos, assets e hashes, clipes sem mídia protegida, rig sockets e estes limites, futuro arena interface, branch e commit. Nenhuma alteração do mapa, combate, rewards, main, uploads/publish/data. |

## Registro final
`development/creature-forge/CREATURE-FORGE-QA.md` e `MODEL-MANIFEST.json` com tabela por ID (model/art/rig/idle/emerge/LOD/export/lab status), sumário comparativo e pendências prioritárias. Exibir um sheet de coleção com todos os 6 colossais ao lado do avatar consistente e mini-bosses, um vídeo curto contínuo por região, não 60 screenshots repetitivas. Não declarar 'boss completo' se só modelo e animação; IA/HP/spawn real/arena/integrated combat permanecem futuras. 

## Gate extra das entradas assinatura (05)
- [ ] 6 storyboards A01–A06 lidos e 6 animações colossais + microdescobertas de mini feitas com rig real, não pop-in.
- [ ] Harness Roblox isolado testa range/LOS, debounce, 2 jogadores, entrada tardia, READY neutro, índice mock e primeiro ataque elegível. Sem dano e runtime real.
- [ ] Torre→perna em B01; mão, olho e passagem de B02; fluxo invertido B03, sombra B04, quatro asas B05, impulso seguro do dummy B06.
- [ ] Clipes in-engine FULL/FAST com personagem e vista normal; caso Studio indisponível, status real e arquivos para reprodução, não alegar validação.
