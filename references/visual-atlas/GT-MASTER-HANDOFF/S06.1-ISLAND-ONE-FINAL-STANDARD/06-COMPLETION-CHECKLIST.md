# Gate integrado de término S06.1 — execute na candidata final, não em uma scene isolada
Preencher o seguinte no QA + ledger do runtime. Uma afirmação PASS exige evidência, não basta descrição. P0/P1 devem ser resolvidas; P2/P3 explícitas, com decisão se requisito não cumprido; se não testável NOT RUN. S06.1 não é aprovação da Ilha 1. 

| Critério obrigatório | Prova concreta |
|---|---|
| Grandeza no primeiro minuto | C01 same camera baseline/new: Heart central, camada alta oeste, destino científico leste, ponte inferior/queda visível em perspectiva, céu aberto. Um print amplo não basta: vista do personagem na chegada. |
| Silhueta inteira | C07 flank: identificar patamares, alturas e janelas; comparar Y nodes T02 e foto S06; perfil não é laje horizontal com pontas iguais.|
| Localização e navegação | Relatório das 21 nodes originalmente existentes, actual vs target coordenadas, 29 edges, áreas 17, campos, spawns, checkpoints, hall offset, vias, retorno; mapa atualizado do runtime e diferenças justificadas. |
| Criação de destinos altos | C04 vista de PALACE, C05 de OBS, V02/03 dock reais e caminho/gancho/linha, não só modelo decorativo inacessível. |
| Pontes inferiores | C06 vídeo UP e DOWN (campo real), L01–L05 2 arcos, faces colidíveis, espaço para câmera; conectam LowerGallery e retorno, não caminho falso. |
| Casas reconhecíveis | Câmera de no mínimo 5 lotes em zona comercial e residencial; comparar repetição inicial, diversidade volume/cor/alturas; interiores selecionados úteis. |
| Vegetação natural | Mesmo ponto High/FAST no campo borda e árvore, folhas irregulares visíveis, grama tufos, sombras/copa, vento clip 10s, sem colisões/custo de 1 script por folha. |
| Água e iluminação | Comparar 3 áreas de cachoeira, céu, pedra/material e sombras; dia/UP, olho perto e longo; high vs fast conserva silhueta e identidade e NÃO esconde telegraph. |
| SkyLines | Piloto anterior + V05/V02/V06/V03/V04, entrar por gancho e proximidade, reverter/frear/soltar, mudança de campo, resgate, móvel/keyboard/controle quando possível. |
| Vida e exploração | Bonded Stores atividade própria, Pulso/Orbit Stones/guardião/Index existentes intactos, Arraia Orbital A01 com vulnerabilidade UP autoritativa e retorno; primeira recompensa idem, solo/cooperativo, sem last hit obrigatório. |
| Onboarding | Inversão cambalhota sem estabilizador, aquisição de equipamento, subida limpa, gancho e dash suave; treino adaptativo que monta espaço escolhido, agente tem papel coerente; áudio candidato não autorizado permanece explicitamente pendente. |
| Sensação real | Uma sessão novato 10–15min, observa espontaneamente lugares altos, escolhe rota e encontra payoff; anotar confusão e segundo destino, sem consulta ao roteiro; não inventar feedback se ninguém disponível. |
| Performance | Mesma câmera e corrida PC high/low antes/depois (p50/95/99, hitch, draw, tris, memória, entrada, servidor), cold/warm 3 passes, teste jogo longo, telefone físico se disponível e FAST reversível, cenário complexo + criatura; não ocultar prejuízo. |
| Projeto reproduzível | Asset source/manifest, no new protected asset, git commits A/B/C/D, build hash, zip preview, QA e registro; S07 LOCKED, main intacta, nenhum gasto/publicação. |

## Regra de encerramento
Relatório final conciso: o que foi feito (pass), o que ainda não é validado (NOT RUN, PARTIAL ou P2/P3), evidências, decisões do criador, arquivos e instruções para abrir o build. Não repetir 40 capturas para dizer a mesma coisa. Nova candidata WAITING-HUMAN, somente o criador pode aprovar. 
