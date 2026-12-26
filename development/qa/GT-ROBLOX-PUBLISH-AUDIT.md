# Auditoria de publicação no Roblox

**2026-12-26, 10h BRT · somente leitura.** Nada foi publicado, alterado ou apagado durante a verificação.

> **Atualização, 12h47:** depois desta auditoria, os criadores autorizaram um [place privado de teste](#publicação-privada-autorizada).

## Conclusão
**Nenhuma build do GRAVITYTOWN foi publicada a partir deste computador ou da conta conectada ao Studio.** Não há Universe ID, Place ID, versão, visibilidade ou link a informar, porque a experiência não existe nessa conta. É por isso que ela não aparece nas experiências recentes.

## Evidências
| Verificação | Resultado |
|---|---|
| Experiências da conta conectada ao Studio | Nenhuma GRAVITYTOWN. Só o lugar padrão da conta e outro projeto do criador |
| Grupos onde a conta pode criar | Nenhum |
| Experiências compartilhadas com a conta | Nenhuma |
| Publicações nos registros locais do Studio (17 a 26/12) | 51 com sucesso, todas do outro projeto. A última foi em 21/12, antes do GT-001 |
| Publicações desde o início do GRAVITYTOWN (25 e 26/12) | **Zero**, em 398 registros de sessão |
| Atividade do Studio depois das 05h15 de 26/12 | Nenhum lugar aberto |
| Arquivos das três builds | SHA-256 idênticos aos do relatório da noite |

## O que provavelmente aconteceu
Ao fim da sessão noturna, o executor perguntou se podia publicar o GT-U01 em modo privado. Chegou a resposta "Autorizo publicar". O executor só havia carregado as ferramentas quando o criador interrompeu e deu a orientação atual. Nenhum comando de publicação foi enviado. A autorização foi tratada como **cancelada**.

## Limites desta auditoria
- **Creator Dashboard:** não consultado. O navegador do executor não está conectado ao Roblox, e ele não digita senhas. A lista acima vem da mesma conta, pelo Studio.
- **Outras contas ou aparelhos:** UNKNOWN. Se alguém publicou por outra conta, só o dono dela pode confirmar.

## Publicação privada autorizada
**2026-12-26, 12h47 BRT.** Depois da auditoria, os criadores autorizaram um place **novo e privado** com a build C, na conta conectada ao Studio, só para o teste no celular. O texto acima continua valendo como registro do que havia antes.

| Item | Resultado |
|---|---|
| Build enviada | `build/GravityTown-GT004U-preview.rbxlx`, SHA-256 `04995e45…` |
| Experiência | Nova. As duas que já existiam na conta não foram tocadas |
| Visibilidade | `PRIVATE`, segundo o Roblox. Para quem está de fora: não jogável, sem nome nem descrição |
| Conteúdo na nuvem | Baixado de volta e comparado: 1.250 objetos, scripts e dados iguais aos da build |
| Convites, lançamento público, compra | Nenhum |
| Desligado na criação | Criação em equipe e uso dos dados do jogo para treinar IA da Roblox |
| "Enable Mesh / Image APIs" | **Desligada.** Só o dono ativa, porque envolve aceitar termos |
| Celular físico | NOT RUN |

Os IDs e o link não ficam neste repositório, que é público. Foram entregues aos criadores. Mudar a visibilidade, convidar alguém ou publicar outra build exige autorização nova.

### Conferência de 26/12, na abertura do GT-005
- **No ar:** a versão 2 do place, gravada às 12h47 BRT, que é a build C. Ninguém publicou por cima.
- **Privada:** sim. Sem sessão da conta dona, o Roblox responde que não é jogável.
- **Aparelhos habilitados:** computador, telefone e tablet.
- **A cidade completa não aparece.** Aberta no Studio do executor e colocada em Play, a versão publicada mostra a cidade simples, porque a opção de malhas continua desligada. Contratos, relógio e rotas funcionam nela.
- **Celular físico:** NOT RUN. Nenhum acesso foi relatado.
- A build D (GT-005) **não** foi publicada. A autorização cobre só a C.

## Condições para publicar
É preciso uma autorização nova e específica. Antes de executar, o executor apresenta: conta ou grupo dono, place de teste isolado, visibilidade privada e a build exata com o SHA-256.
