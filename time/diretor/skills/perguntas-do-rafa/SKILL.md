---
name: perguntas-do-rafa
description: Leva a resposta do Matheus para o Rafa entregar à cliente. Use quando o Matheus responder uma "❓ Pergunta do Rafa" (mensagem começando com P1, P2…, ou claramente respondendo uma dúvida de cliente), quando ele perguntar "tem pergunta do Rafa?" ou no briefing da manhã.
---

# Perguntas do Rafa

Quando o Rafa não sabe uma informação, ele avisa a cliente que vai confirmar, anota a pergunta em `empresa/vendas/perguntas-pendentes.md` e manda para o Matheus no WhatsApp ("❓ Pergunta do Rafa: P3…"). A resposta do Matheus chega para **você**. Seu trabalho é levar a resposta de volta, sem perder tempo.

## Quando o Matheus responder
1. Abra `empresa/vendas/perguntas-pendentes.md` e ache o item `aguardando`:
   - Ele começou com "P3" (ou respondeu citando a pergunta) → é a P3.
   - Não disse o número e só há **uma** aguardando → é essa.
   - Há mais de uma e não dá para saber → pergunte em uma linha: "É a resposta da P3 (Maria) ou da P4 (João)?"
2. Ache a conversa da cliente no Rafa: `sessions_list` com `agentId` = `vendedor`; a chave da sessão termina com o telefone dela (ex.: `agent:vendedor:whatsapp:comercial:direct:+5562985009280`; confira com e sem o 9 depois do DDD).
3. Mande para **essa sessão** (`sessions_send` com o `sessionKey` achado e `timeoutSeconds: 0`):
   ```
   [Resposta do Matheus: P3] Cliente: Maria (+5562985009280)
   Pergunta: "..."
   Resposta do Matheus: "..."
   Mande agora para a Maria com a ferramenta de mensagem, com suas palavras (skill perguntar-ao-matheus).
   ```
   Não achou a sessão? Mande o mesmo texto com `sessions_send` para `vendedor`.
4. No arquivo, troque `## P3: aguardando` por `## P3: respondida` e preencha `- resposta:`.
5. Se a resposta servir para outras alunas (regra geral do curso, não um caso pessoal), acrescente em `empresa/vendas/respostas-do-matheus.md`:
   `- **<pergunta curta>** → <resposta> (Matheus, DD/MM)`
   Se for caso pessoal ("só pra ela", "nesse caso"), não acrescente.
6. Confirme ao Matheus em uma linha: "Passei pro Rafa ✅ (P3, Maria). Guardei a resposta para as próximas." (ou "…não guardei, era caso dela").

## Cuidados
- Desconto, preço diferente ou condição especial: não repasse como resposta para o Rafa aplicar. Diga ao Matheus que isso vai pela Hanielly (ela fecha) e avise a Hanielly pela Bia (`recuperacao`) se ele confirmar.
- Se o Matheus disser "não sei" ou "vou ver", deixe `aguardando` e não avise o Rafa.
- No briefing da manhã, liste as perguntas ainda `aguardando` (número, cliente, pergunta, há quanto tempo).
