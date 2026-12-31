# TEMPLATE · MASTER-PROGRESSION (copiar para development/MASTER-PROGRESSION.md no RUNTIME)
Design revision: [SHA exato do MASTER HANDOFF 03]. Runtime branch: [verificado]. Runtime HEAD/candidata inicial: [verificado]. Última alteração: [data]. Criador autorizou: [S00 ou etapa explícita]. Gate humano Ilha 1: PENDING, a menos que confirmação explícita e commit. **Não preencher com resultados fictícios.** Este template começa com tudo PENDING e não representa o andamento real; preservar histórico de runtime, só atualizar com fato comprovado.

Tipos: PENDING (aguarda execução), RUNNING, PARTIAL (algo falta), BLOCKED (bloqueio), FAIL (teste rodou falhou), NOT RUN (não testado; campo de teste, não PASS), PASS (verificado), ADOPTED/PASS (já existia em candidato verificado e prova anexada), WAITING-HUMAN (art/audio/ilha precisa aprovação), SKIPPED-AUTHORIZED (exceção explícita, motivo/creator cita). 
P0/P1 crítico ou gate humano pendente impede próxima etapa; não pular automaticamente. 
| Etapa | Estado inicial | Candidata / commit / QA | Evidência | Ação pendente |
|---|---|---|---|---|
| S00 diagnóstico Prompt2 | PENDING | — | — | localizar e avaliar |
| S01 feel/tutorial | PENDING | — | — | somente depois de S00 |
| S02 SkyLines | PENDING | — | — | — |
| S03 combate | PENDING | — | — | — |
| S04 mundo vivo | PENDING | — | — | — |
| S05 Index/Instituto | PENDING | — | — | — |
| S06 gate Ilha1 | PENDING | — | — | aprovação humana obrigatória |
| S07 a–e | LOCKED | — | — | Ilha1 aprovada e despacho explícito |
| S08 a–e | LOCKED | — | — | Ilha2 aprovada e despacho |
| S09 a–e | LOCKED | — | — | Ilha3 aprovada e despacho |
| S10 a–e | LOCKED | — | — | Ilha4 aprovada e despacho |
| S11 a–e | LOCKED | — | — | Ilha5 aprovada e despacho |
| S12 | CONCEPT | — | — | confirmar se Meridian existe/lei |
| S13 a–e | LOCKED | — | — | opção separada Downtown |

## Último handoff (atualizar após cada execução)
- Requisição do criador / etapa autorizada:
- Commit runtime anterior conhecido:
- Commit final / branch / build (path real e SHA-256):
- QA e comparação pranchas (links):
- O que foi adotado (prova/commit):
- Sistema(s) alterado(s), escopo:
- Testes executados (suite, ambiente/device, comando, resultado):
- Testes NOT RUN, por quê e procedimento:
- Performance antes/depois (mesma condição, p50,p95,p99, memory/triangles/drawcall e hardware) ou NOT RUN:
- Mídia de evidência real (4–8 imagens com propósito/vídeo, não repetir):
- P0/P1/P2, bloqueadores e decisões do criador:
- Gate humano (PENDING/APPROVED + data/commit/mensagem/pontos):
- Próxima etapa elegível identificada:
- Ordem do próximo comando:
- Se partial/block, ação mínima para retomar:
- Se houver alterações não autorizadas, reportar e não apagar trabalhos existentes.

## Regional (quando autorizada)
Para cada S07+ subgates a–e, adicionar cinco linhas a tabela; não executar mais de um por "próxima etapa": a geometry/law, b arte/iluminação, c travessia/exploração, d encontro/progresso, e integração/gate humano. Manter check de aprovação por região. Não aprovar para o criador.

## Comando de continuidade
"Execute a próxima etapa do MASTER HANDOFF 03." Leia prompt mestre, último QA e esta tabela, confirme HEAD e próximo elegível; retome P0/P1/blocked primeiro, atualize ledger e pare no gate. Nenhum deploy público por esse comando.
