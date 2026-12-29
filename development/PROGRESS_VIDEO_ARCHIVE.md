# Progress video archive — GRAVITYTOWN

> **D-FAST-01, 29/12 — cadência atual:** durante fila autônoma M–P, apenas **um vídeo real de 60–120s** do último candidato verificável no término, mais screenshots simples quando úteis. Preservar todos os MP4/masters anteriores e registros honestos, não excluir/reescrever. Sem refilmar comparativos, montagem ou capturas por microbuild. Se captura indisponível, log e continuar. [Política](PRODUCTION_EFFICIENCY_STANDARD.md) prevalece sobre frequência histórica abaixo; filmar marcos maiores e comparações na Beta/marketing sem simular o passado.

## Purpose
Save actual gameplay footage from the earliest functional prototypes onward. Every clip has two uses: (1) evidence for technical/gameplay review, (2) future organic marketing and before/after edits. Use real builds, not cinematic simulations passed off as gameplay. Do not delay the actual development task to produce polished ads.

## Storage and workflow
1. Record a simple screen capture of the actual Roblox Studio playtest/build. Keep the original recording intact; use a short uninterrupted sequence whenever practical. Prefer native 16:9/1080p at 30 fps or highest practical quality; no music, filters, fake effects, time interpolation or distracting overlays. Show HUD/inputs when helpful for review; optional second view without debug HUD only if easy.
2. Send the playable MP4 directly to the creators **first**, in their chat or as a downloadable attachment, so they can forward it to ChatGPT for immediate review.
3. Store a copy in `progress-videos/` (video-only archive; marker file only until first recording); name `YYYY-MM-DD_GT-001_build-or-short-commit_v01_gravity-test.mp4`. If comparing two states, record the same landmark, route, camera framing and action where possible. Separate additional clips with meaningful names.
4. Save future videos additively: never overwrite an earlier prototype clip. Use a safely sized MP4 preview for the repository and retain original-quality footage in the team's authorized archive if larger. If a file is too large for a normal commit, do not split/delete originals or invent links: use the team's approved LFS/archive workflow, record real access link/path and ask if needed. The repository is public; do not accidentally expose private screens, credentials, personal information, or unapproved raw material. Record just game footage.
5. Register each recording in `development/PROGRESS_VIDEO_LOG.md`: filename/path, real build/commit, task, capture date, actions observed, capture conditions, limitations, and future comparison target. Do not claim a recorded test passed if it wasn't shown or actually run.
6. Once reviewed by the creators/ChatGPT, add the observations and next actions, without changing/replacing the original evidence.

## Initial capture
GT-001: demonstrate the actual gravity and anchoring test the creator reports worked, including visible phase and change, anchored vs released avatar, controlled movement and safe return (as implemented). Show recovery/two clients if already testable; otherwise report explicitly in the log. If Claude cannot control Studio or record video, provide concise exact capture steps to the creator and wait for their real footage. A mock video, generated animation, or staged scene is NOT evidence of runtime behavior.

This is a standing workflow for every future meaningful milestone and eventual "look how it started / look at it now" marketing. Do not post any clip publicly to social platforms without creator approval.


## D-AUTO-01 — arquivo de evolução no início da Functional Alpha
A cada candidato significativo, manter um vídeo real representativo de 2–4 min e, se prático, um take curto comparável de 15–30s (Clockgate spawn/dispatch, vista oeste Roof 7, rota/doca de Roofline e ampliação, volta/recompensa). Usar builds históricos originais ou os clipes existentes, jamais reconstituir falsamente o passado. Não gastar a sessão fazendo edição. Enviar ao chat primeiro quando possível, ainda que criadores ausentes; se acesso/captura/envio faltar, registrar fato, fornecer caminho autorizado, continuar trabalho independente. Indicar manual vs script, data, SHA de fonte/build/MP4, qualidade/resolução, condições, dispositivo, HUD, ações e limites, links de arquivo e comparação. Preservar masters, usar derivados leves, seguir [política de storage](REPOSITORY_ASSET_POLICY.md). Não publicar externamente ou transferir arquivos sensíveis, não duplicar masters nem apagar histórico.
