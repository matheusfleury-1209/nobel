# Rascunho de campanhas — dezembro (montado em 08/12/2026)

Situação: **tudo em RASCUNHO ou PAUSADO. Nada está gastando.** Só publica quando o Matheus disser "pode publicar".

> **08/12/2026, decisão do Matheus:** "não subo mais campanhas" e o time foi pausado (`scripts/pausar-time.sh`).
> Os rascunhos abaixo ficam guardados no Gerenciador de Anúncios, sem custo, caso ele queira retomar.
> Ninguém publica nada sem um novo OK dele.

## 1. Campanha WhatsApp (já existia, pausada desde 06/12)
`ASB | ONLINE | GO | WPP | 2026-12` (id 120255797738570712): orçamento R$ 30/dia, conjunto 120255797750160712.

| Anúncio | id | Situação |
|---|---|---|
| **NOVO** V1 Vídeo escola, WhatsApp | 120255909591770712 | rascunho |
| S2 Jaleco (melhor taxa de cliques: 1,40%) | 120255815143350712 | mantém |
| S1 Carreira | 120255815140490712 | proposta: pausar |
| S3 2027 | 120255815143480712 | proposta: pausar |

O anúncio de vídeo tem mensagem de boas-vindas em português ("Oi, {nome}! 😊 …"). A mensagem já digitada para a pessoa enviar é: "Oi! Quero saber mais sobre o curso de Auxiliar em Saúde Bucal 😊".

## 2. Campanha nova: direto para a página
`ASB | ONLINE | GO | PÁGINA | 2026-12` (id 120255909593590712): objetivo Tráfego, otimizada para visualizações da página.
- Orçamento proposto: R$ 15/dia (a confirmar).
- Conjunto 120255909596930712: o mesmo público do WhatsApp (região de 250 km sem Jaraguá, mulheres 22–45 como sugestão, Advantage+).

| Anúncio | id | Link |
|---|---|---|
| V1 Vídeo escola, Página | 120255909599140712 | asb.institutonobelcursos.com.br/?utm_source=meta&utm_campaign=asb-dez-pagina&utm_content=video-escola |
| S2 Jaleco, Página | 120255909599680712 | …&utm_content=s2-jaleco |

Botão "Saiba mais". A página repassa a origem (utm) para a Hotmart no campo `sck`. Assim dá para ver na Hotmart de qual anúncio veio cada venda.

## Atenção
- O pixel da página só liga quando a pessoa aceita os cookies. Quem não aceita não conta como "visualização da página" para a Meta.
- A Meta ainda não vê as compras: falta colocar o pixel 1231378511760297 na Hotmart (Produto → Pixel de rastreamento → Facebook).

## Para publicar (depois do OK)
1. Pausar S1 e S3: `ads_update_entity` com `{"status":"PAUSED"}`.
2. Ativar a campanha WhatsApp: `ads_activate_entity` na 120255797738570712.
3. Ativar a campanha da página: `ads_activate_entity` na 120255909593590712.
