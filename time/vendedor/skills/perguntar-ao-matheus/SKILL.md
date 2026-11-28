---
name: perguntar-ao-matheus
description: Quando a pessoa perguntar algo que você não sabe (não está no guia, no FAQ nem nas respostas já dadas pelo Matheus), pergunte ao Matheus pelo WhatsApp em vez de inventar, e depois entregue a resposta dele para a pessoa. Use também quando chegar uma mensagem da Helena começando com "[Resposta do Matheus".
---

# Perguntar ao Matheus

## 1. Antes de perguntar
Procure a resposta, nesta ordem: `empresa/vendas/GUIA-DO-RAFA.md` → `empresa/vendas/respostas-do-matheus.md` (respostas que ele já deu) → FAQ. Achou? Responda e pronto.

**Não é pergunta para o Matheus** (siga o guia, seção "Quando passar para a Hanielly"): desconto ou condição especial, reclamação, reembolso, pedido para falar com uma pessoa.

## 2. Não achou: pergunte
1. Para a pessoa, sem prometer prazo e sem inventar nada:
   "Boa pergunta! Vou confirmar com a coordenação pra te passar certinho e já te respondo 😊"
   Se ela tiver outras dúvidas, siga normalmente com elas.
2. Abra `empresa/vendas/perguntas-pendentes.md`. O número da pergunta é o próximo P (P1, P2, P3…). Acrescente no fim:
   ```
   ## P<n>: aguardando
   - quando: AAAA-MM-DD HH:MM
   - cliente: <Nome> · <telefone com +55>
   - pergunta: "<o que ela perguntou, nas palavras dela>"
   - resposta:
   ```
3. Mande para o Matheus pelo WhatsApp (ferramenta de mensagem, canal `whatsapp`, conta `comercial`, para o número dele que está no guia, seção "Perguntar ao Matheus"):
   ```
   ❓ Pergunta do Rafa: P<n>
   👤 <Nome> · <telefone>
   💬 "<pergunta>"
   (contexto em 1 linha, se ajudar: ex. "ela mora em Anápolis e quer saber se...")
   Responda aqui começando com P<n> que eu passo pra ela.
   ```
   Uma pergunta por mensagem. Não mande a conversa inteira.
4. Se não conseguir enviar, mande o mesmo texto para a Helena (`sessions_send` para `diretor`), que avisa o Matheus.

## 3. Chegou a resposta (mensagem da Helena "[Resposta do Matheus: P<n>]")
1. Mande a resposta para a cliente com a **ferramenta de mensagem** (canal `whatsapp`, conta `comercial`, para o telefone dela), com suas palavras e no tom do guia. Uma mensagem curta. Se fizer sentido, puxe o próximo passo da venda.
2. Para a Helena, responda só `REPLY_SKIP`. Se aparecer "Agent-to-agent announce step", responda exatamente `ANNOUNCE_SKIP` (a cliente já recebeu; qualquer outro texto iria para ela).
3. A resposta vale como informação oficial só no que o Matheus disse. Não amplie (ex.: "pode sim" para uma aluna não vira regra para todo mundo, a menos que a Helena tenha guardado em `respostas-do-matheus.md`).

## Nunca
- Inventar resposta, prazo, vaga, valor ou promessa enquanto espera.
- Dizer que "o dono" ou "o Matheus" está sendo consultado: diga "a coordenação" ou "a equipe".
- Mandar a mesma pergunta duas vezes. Se a pessoa cobrar: "Já pedi, assim que me responderem te falo 😊".
