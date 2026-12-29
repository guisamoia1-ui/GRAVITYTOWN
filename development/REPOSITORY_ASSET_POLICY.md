# GRAVITYTOWN — Política de repositório, builds e arquivo audiovisual

> **D-FAST-02 / D-WORLD-01 — direção atual, após P (29/12/2026):** fases 1–3 implementadas localmente; próxima fila **Q–S World Alpha**, autorizada para execução local isolada após o despacho do criador, sem revisão intermediária. [Despacho](../prompts/GT-W-AUTONOMOUS-Q-S-WORLD-ALPHA.md) · [Padrão enxuto](PRODUCTION_EFFICIENCY_V2.md) · [Revisão P](GT-D-REVIEW-WORLD-ALPHA.md). Prevalece sobre esperas de gate para início local de Q–S e cadência antiga de QA/vídeos/builds. U/D/W-GATE externos pendentes; não publicar, settings/API, DataStore real, gastos, merge main ou exclusão. P0/P1 crítico local bloqueia dependência. Um ZIP final, vídeo curto se viável. Fase 5 T+ ainda não iniciada.

> **D-FAST-01 29/12:** L contém ~1,195 GB lógicos (não pack/clone), 16 MP4. Nesta fila M–P, versionar código/arte fonte + manifests por marco e **um único novo binário final reconstruível e um MP4 curto**; guardar intermediários localmente se realmente gerados, registrar hash/commit/acesso. [Política de produção eficiente](PRODUCTION_EFFICIENCY_STANDARD.md). Sem deletar builds/vídeos antigos, sem migrar/rewrite ou custos.
26/12/2026 · Complemento D-SCALE-01. **Manutenção preventiva**, não migração executada. GitHub mantém memória e coordenação MISTERS + Claude + ChatGPT. Não eliminar, reescrever ou publicar dados inadvertidamente.

## Snapshot atual (leitura GitHub, 26/12/2026)
A metadata do repositório reportou `size=285165` KB (~278 MiB, aproximação de tamanho armazenado). O tamanho lógico dos arquivos da árvore completa da branch de design a648d24, não o mesmo que tamanho do pack/clone, é cerca de 423 MB decimais; os principais grupos:
| Grupo | Bytes observados (aprox. MB) |
|---|---:|
| progress-videos | 200,2 |
| assets | 105,7 |
| builds congeladas | 59,2 |
| references | 44,1 |
| development/QA/docs | 13,4 |
| src/ | 0,33 |
Portanto código não é gargalo: vídeos/builds/malhas e imagens dominam. O repositório é público; não guardar segredos, dados de usuários, identificadores/links privados de experiências ou filmagem com dados sensíveis. A publicação C é privada segundo registro do executor, não implica permissão de redistribuir seu link. Não migrar agora nem alegar que GitHub está indisponível: medir periodicamente e escolher estratégia antes de crescimento excessivo.

## 1. Fonte de verdade e tipos
- Código, scripts, configs, testes, manifests, documentação, referência/proveniência e planos são a fonte versionada. Arquivos pequenos e fontes editáveis originais necessárias para reconstrução ficam rastreáveis. Evitar copiar a mesma biblioteca por bairro; referenciar assets por ID/hash e compartilhar módulos/materiais. Não excluir assets “não usados” enquanto fazem parte do catálogo autorizado.
- Builds: congelar apenas releases/checkpoints significativos, não cada teste intermediário. Registro permanente: GT-ID/build version, SHA-256, commit fonte, script/versão do toolchain, tamanho, localização, acesso, QA e instrução de restauração. Arquivos gerados intermediários/cache/logs de usuário ficam fora de Git quando não são entregáveis. Nunca sobrescrever checkpoint existente. Reproduzir ou recuperar o arquivo a partir de tag/commit e manifest.
- Vídeos: **preservar os originais históricos**, por importância de marketing e auditoria. Registrar GT-ID, commit, data, take, duração, resolução, variante, hash, origem, localização, autorização e se captura manual/script/conceito. Preferir 1 gravação representativa por milestone e comparação quando útil; previews leves são derivados, não substituem originais. Comprimir cópias de evidência somente sem prejudicar legibilidade e preservar original de marketing. Deduplicar por SHA/ID, não pelo nome.
- Imagens/referências e assets: previews comprimidos, manter masters autorizados e originais rastreáveis; mapas/diagramas e catálogo com caminho/ID, nenhum download duplicado. Arquivos de trabalho Blender/cache não entram automaticamente; se necessários para reprodução, manter no arquivo de produção autorizado.

## 2. Gatilhos internos de revisão (não limites oficiais do GitHub)
A cada milestone grande, medir `git count-objects -vH`, tamanho lógico do checkout, tamanho do pack/clone, top blobs, quantidade de versões de binários, tempo real de checkout/push (ou metadata/árvore pela API se não houver clone). Registrar método, data e tendência. Sugestão de avisos: árvore ativa passando 500 MB, arquivo novo >25 MB, aumento >25% de um marco, clone/push lento ou mais de uma build pesada por etapa. Não são limites da plataforma ou ordem de excluir. Ao passar, planejar armazenamento de mídia/checkpoints.
- Primeiro otimizar sem risco: ignorar temporários, eliminar duplicidade apenas em novos arquivos, usar catálogo/cache externo autorizado para intermediários, gerar thumbnails pequenos; reduzir resolução/codec de cópias não-masters, manter direitos e origem. Verificar tamanho antes/depois e capacidade de reconstrução.
- Quando precisar transferir grandes entregáveis novos, considerar entre Git LFS (verificar quotas/custos/regras atuais), assets de GitHub Releases/checkpoints (verificar políticas/limites), ou biblioteca/armazenamento autorizado pelos criadores. Escolher com base em acesso de Claude e criadores, recuperação confiável, custos, privacidade e preservação histórica. Não criar conta/pagar/reconfigurar acesso sem consentimento. Confirmar ferramentas disponíveis e documentação oficial na implementação. 
- Não mover arquivos antigos para simplesmente apagar do Git: isso não reduz blobs históricos por si só. **Reescrita de histórico/force push, migração massiva LFS ou remoção permanente exigem autorização específica e plano de backup, sincronização de todos os colaboradores, tags/PRs/links e recuperação validada.** Não fazer agora.
- Para qualquer arquivo movido: criar manifest e link novo, verificar hash e download/reconstrução de origem/destino antes de retirar a cópia antiga (se autorizado). Manter todos os checkpoints e evidências utilizáveis, testar link via acesso de executor e criadores. Não usar links expiráveis como única cópia; proteger origem/privacidade. 
- Registrar mudança de armazenamento em decision log e status e incluir plano de rollback. Se status de acesso conflitante ou falta autorização, manter original e reportar.
 
## 3. Opção futura de organização
`src/`, `tests/`, `tools/`, `world/`, `systems/`, `prompts/`, `development/` continuam fontes e histórico. `assets/` é catálogo com fontes e masters quando praticável; `references/` é canon visual; `build/` e `progress-videos/` podem passar a manifestos/índices + arquivos relevantes em armazenamento autorizado quando escala exigir. Não criar novo repositório/serviço sem necessidade ou autorização. Preservar a política [PROGRESS_VIDEO_ARCHIVE](PROGRESS_VIDEO_ARCHIVE.md) e seu log.
