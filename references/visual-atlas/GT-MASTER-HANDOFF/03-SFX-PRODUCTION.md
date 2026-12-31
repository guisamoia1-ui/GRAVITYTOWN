# 03 — SFX production sheet · referência sonora original
Complemento de [FEEL-01](../01-GRAVITY-TOWN/GT-RESET-03-LIVING-ISLAND/GT-RESET-03-SENSORY-FOLLOWUP.md) e [FEEL-02](../01-GRAVITY-TOWN/GT-RESET-03-LIVING-ISLAND/GT-RESET-03-STABILIZER-LESSON.md), não gravações nem sons publicados. A autorização deste pacote é criar referências e implementação local conforme etapa, não compra/uso de provider pago, upload ao Roblox, aquisição de assets externos, ou imitação de música de jogos. O criador escolhe e aprova arquivos reais. Os briefs em inglês podem ser enviados a um gerador autorizado de SFX original ou implementados por sound designer. A qualidade de uma gravação não pode ser provada por descrição.

| Cue | Duração alvo | Princípio e prompt original em inglês |
|---|---|---|
| GT_BELL_WARN | 2.5–3.5 s | One monumental warm bronze bell struck once in a vast open-air floating stone city, rounded low body with clear warm metallic harmonics and airy natural tail, dignified civil warning, no melody, speech, drums or background. |
| GT_BELL_CONFIRM | 1.2–1.8 s | A single tighter secondary strike of that same warm monumental civic bronze bell, clear initial transient, short decay, calm anticipation, isolated no melody, no music or voice. |
| GT_SHIFT_UP | 1.2–1.5 s | Brief soft pressure implosion then smooth ascending resonant airy sweep, subtle warm metallic shimmer and contained spatial tail, conveys gravity reversing upward; no explosion, music, dialogue, hook or pitched tune. |
| GT_SHIFT_DOWN | 1.2–1.5 s | Related smooth descending air-pressure resonance settles into contained soft low thump, same warm metallic color, clean compact tail, no explosion or music. |
| GT_ASCEND | 0.45–0.85 s | Cloth gently lifts, smooth airy upward release, controlled powerful soft transient, no generic jump cartoon sound, jet engine or music. |
| GT_STABILIZER_ON | 0.5–0.9 s | Tiny precision brass gyroscope clicks into traveler's leather belt, brief subtle resonant air pulse and mechanical confirmation, no music or voice. |
| GT_SKYLINE_CLIP | 0.3–0.6 s | Compact brass hook clips into a moving carriage grip with clean soft metallic lock and taut cable tension, short distinct confirmation, no clatter. |
| GT_SKYLINE_GLIDE | 3–5 s loop | Refined quiet wheeled cable trolley glide, soft restrained rolling contact with airy wind, seamless and controllable by travel speed, no engine roar or music. |
| GT_RELEASE | 0.25–0.5 s | Brief mechanical unlatch click followed by delicate air release, short and clearly distinct from lock and attack. |
| GT_AIR_DASH | 0.35–0.55 s | Precise compact forceful displacement of air, crisp transient and short clean tail, not explosion or boing, no music. |
| GT_GUARDIAN_GATHER | 0.5–1.0 s | Small floating ivory brass mechanism closes three orbital plates, softly rising pressure and clearly readable mechanical charging cue, no harsh alarm, no tune. |
| GT_GUARDIAN_OPEN | 0.4–0.8 s | Mechanical ivory and brass plates release, airy clean harmonic pressure drops, readable vulnerable opening, no music. |
| GT_ANCHOR_COMPLETE | 0.5–0.9 s | Single civic gravity anchor engages, a soft metallic lock and brief nonmusical atmospheric push, positive completion without loot fanfare or melody. |

## Pipeline e critérios
- Salvar originais autorizados WAV, versão, origem/direitos e descrição; exportar compatível com Roblox apenas se autorizado. Não inventar IDs. Não transformar gravação em waveform de UI. Conservar fallback e status PENDING/CANDIDATE/APPROVED/IMPORTED/VERIFIED; atualizar manifest e SoundBook só por assets realmente acessíveis. Nenhuma credencial ou token no repo. Não gastar nem transferir dados à parte sem autorização. 
- Separar fonte do mixer. Sino físico espacial + pessoal legível sem duplicar, dedupe por phaseId e fieldId. Warp WORLD (pitch/lowpass/flanger) já existe, moderado ~1.3 s, não aplicar aos avisos ou action crítica. Cues de deslocamento seguem estado/velocidade, prioridade/volume/caps, não spawn por frame. UP/DOWN intencionalmente reconhecíveis. Ajustar volumes no contexto real, verificar picos, caudas, clique, silêncio, overmix, headphone e celular. Audio-only reference não demonstra sincronização física. 
- Cada ilha preserva gramática (pré-aviso, confirmação, transição, movimento) com timbre: madeira/raiz Coroa, água/coral Azure, arenito/bronze Sunfall, vento/basalto Tempest, cristal Frostveil, grave/mineral bioluminescente Downtown. Sem criar músicas agora. Meridian conceitual. 
- Entrega futura: arquivo por cue, tabela duração real, status/direitos, short comparison real gameplay −10s a retorno; usuários identificam flip sem HUD e entendem sem som. Se áudio original não foi criado/ouvível, registrar pendência real; não confundir este briefing com asset final.
