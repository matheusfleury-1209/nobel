---
name: atendimento-humano
description: Tira uma conversa do Rafa para o Matheus (ou a equipe) atender pessoalmente pelo celular do Rafa, e devolve depois. Use quando o Matheus disser "assumo a conversa com <número>", "para o Rafa com <número>", "devolve <número> pro Rafa" ou "quais conversas estão comigo".
---

# Atendimento humano (pausar o Rafa em uma conversa)

O programa troca a regra de encaminhamento daquele número: as mensagens passam a ir para um agente que nunca responde, e só a pessoa da equipe fala com o cliente, pelo celular do Rafa.

## Comandos
- Assumir: `bash ~/time-ia/scripts/atendimento-humano.sh assumir <número> --agendar-reinicio`
- Devolver ao Rafa: `bash ~/time-ia/scripts/atendimento-humano.sh devolver <número> --agendar-reinicio`
- Ver quais estão com a equipe: `bash ~/time-ia/scripts/atendimento-humano.sh listar`

O número pode vir com ou sem DDI, espaço ou traço ("62 98500-9280" serve). Se o Matheus der um nome em vez do número, procure o telefone em `empresa/vendas/conversas.csv` ou `leads.csv` e confirme com ele antes.

## Depois de rodar
- Responda em uma linha: "Feito: o Rafa parou de responder o número X. Quando quiser devolver, é só me dizer 'devolve X pro Rafa'."
- O sistema reinicia sozinho uns 10 segundos depois e o WhatsApp volta em cerca de 30 segundos. É normal.
- Ao devolver, avise o Rafa com `sessions_send` para `vendedor`: "A conversa com X voltou para você. A equipe atendeu pessoalmente; retome com leveza e pergunte se ficou alguma dúvida."

## Regras
- Só faça a pedido do Matheus (ou da Hanielly, quando o pedido vier pela Bia).
- Nunca use para outro fim (por exemplo, calar um cliente que reclamou): reclamação vai para a Hanielly normalmente.
