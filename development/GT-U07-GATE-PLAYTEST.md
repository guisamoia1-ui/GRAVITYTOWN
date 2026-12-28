# GT-U07 — o playtest único do U-GATE (25 a 35 minutos)

> Candidata **L**, `build/GravityTown-GTU07-preview.rbxlx`. **Não publicada.** Este roteiro substitui os das builds E a K: não é preciso repetir nenhum deles.
> Passar aqui não aprova o U-GATE sozinho. A aprovação é uma frase dos criadores, por escrito.

## Antes de começar
| Quem | O quê | Tempo |
|---|---|---|
| Criadores | Autorizar que a build L substitua a C **no place privado que já existe**. A C continua guardada no repositório e no histórico de versões do Roblox | 1 min |
| Dono da experiência | Ligar **Creator Dashboard → Configure → Settings → Enable Mesh / Image APIs** e ler os termos que o Roblox mostra. Sem isso, a cidade aparece na versão simples, que também funciona | 2 min |
| Executor | Publicar, conferir que a versão publicada é a do hash da QA e avisar | fora do seu tempo |

**Não é preciso** ligar "Studio Access to API Services", mudar quem pode entrar nem tornar nada público.

O progresso grava em um armazém **só de teste**, `CourierProfiles_Test1`, que nunca foi usado. Ele pode ser apagado inteiro sem tocar em jogadores futuros, que terão outro nome.

## Parte 1. Do zero, no celular (12 minutos)
Entre pelo aplicativo do Roblox, com som, sem ler nada antes. Uma pessoa joga, outra anota a hora.

| Olhe | Anote |
|---|---|
| Toque em JOGAR até o avatar obedecer | segundos |
| Primeira argola segurada | segundos desde a entrada; precisou tocar mais de uma vez? |
| Primeira entrega paga | minutos; onde ficou em dúvida? |
| A gravidade virou com você na rua | você entendeu para onde ir? |
| Dois minutos parado na praça, olhando em volta | o celular esquentou? travou? |

Ligue o contador de FPS do Roblox (menu do Roblox → Configurações → Estatísticas de desempenho) e anote o número na praça e na rua do mercado. **30 ou mais nos dois lugares é a meta.** Só aparelho real responde isso.

## Parte 2. O que você ganhou fica? (6 minutos)
1. Compre o **Mk II** no Dispatch assim que tiver 300 Credits e vista a peça.
2. Aceite uma encomenda, pegue a caixa e **feche o aplicativo** no meio do caminho.
3. Espere um minuto e entre de novo. Confira:

| Tem de estar | Não tem de estar |
|---|---|
| Os mesmos Credits, menos nada | A caixa que estava nas costas |
| Mk II comprado **e no pulso** | A encomenda aberta |
| A licença, se já tinha | |

4. Entre com a **mesma conta em outro aparelho** enquanto o primeiro joga. Um dos dois deve dizer que o arquivo está aberto em outro lugar e parar de ganhar. Nenhum dos dois pode perder dinheiro.

## Parte 3. Os dois juntos (6 minutos)
Criador e sócio no mesmo servidor, cada um em um aparelho.
- Vocês se veem? Um atravessa o outro no balcão, sem empurrar?
- Façam a mesma entrega ao mesmo tempo. Cada um recebeu a sua, uma vez só?
- Subam juntos por um poço na virada. O outro treme ou salta?

## Parte 4. Passeio livre (5 minutos)
Escolha um bairro no mapa e vá até ele pelo guia. Depois aperte **BACK TO SAFETY** em algum lugar difícil. Voltou ao lugar certo?

## Parte 5. A decisão (3 minutos)
1. Uptown está boa o bastante para ser a primeira metade do jogo? **Sim, não, ou sim depois de** corrigir uma lista.
2. O que impede? Só o que impede. Estética fica para a fase 5.
3. Podemos começar Dropgate, o primeiro bairro de Downtown?

## Pare e avise na hora se
- dinheiro, licença ou peça sumir ou aparecer em dobro;
- alguém ficar preso sem que BACK TO SAFETY resolva;
- o jogo fechar sozinho;
- outra pessoa que vocês não convidaram conseguir entrar.

Mande a hora, o lugar e um print. Não é preciso repetir o erro.

## O que o executor faz ao mesmo tempo
| Tarefa | Prova |
|---|---|
| Conferir versão e hash publicados | registro na auditoria de publicação |
| Ler os erros do servidor e do cliente no painel do Roblox | lista na QA |
| Ler o armazém de teste **só pelas chaves dos dois participantes**, depois do sim de cada um | revisão, hora e status; nunca valores ou nomes no repositório público |
| Medir memória e tempo de entrada pelo painel de desempenho | tabela na QA |

### Roteiro do Data Store privado
1. Entrar, ganhar, comprar, sair. Conferir que a revisão subiu e que a trava foi solta.
2. Sair com a caixa na mão. Conferir que o dinheiro ficou igual.
3. Duas sessões na mesma conta. Conferir que só uma grava.
4. Fechar o servidor pelo painel, com um jogador dentro. Conferir que a última compra está lá.
5. Apagar as chaves de teste, se os criadores pedirem.

**O que o jogo promete:** o que foi pago, comprado ou concedido é gravado cerca de um segundo depois, e o painel só diz "Progress saved" quando o Roblox confirma. Se o servidor cair exatamente nesse segundo, a última entrega pode se perder. **Nunca é zero**, e o texto do jogo não diz que é.

## Voltar atrás
No Creator Dashboard, **Version History** do place privado guarda a build C. Voltar a ela leva um minuto. Quem gravou progresso na L não perde o arquivo: a C não lê nem escreve nele.

## Sem publicar
Quem quiser ver a cidade antes pode abrir o arquivo no Studio e dar Play. Vale para olhar e para as partes 1 e 4 no computador. **Não vale** para celular, internet nem salvamento.
