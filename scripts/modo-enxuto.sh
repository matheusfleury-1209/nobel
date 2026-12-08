#!/usr/bin/env bash
# Modo enxuto (decisão do Matheus, 02/12/2026): cortar o máximo de gasto de IA sem parar o que vende.
# Fica funcionando:
#   - Rafa (vendedor) atendendo no WhatsApp, no Haiku, com os lembretes de follow-up (9h e 15h, seg-sex)
#   - Helena (diretor) respondendo quando você chama + o briefing da manhã (8h05)
#   - Bia (recuperacao) com a fila de recuperação de checkout
#   - Tudo que roda sem IA: Hotmart, Meta, vigia/alarme, recebedor de avisos, backup, registro de conversas
# Desliga:
#   - "heartbeat": agente acordado a cada 30 min sem ninguém pedir (padrão do OpenClaw)
#   - "dreaming": faxina de memória de madrugada em todos os agentes (padrão do OpenClaw)
#   - todas as outras rotinas "[time] ..." (posts, garimpo, revisões, resumos extras, checagens)
#   - modelo mais caro nos agentes que quase não trabalham (todos no Haiku, menos a Helena)
#
# Uso:      bash scripts/modo-enxuto.sh
# Desfazer: bash scripts/modo-enxuto.sh --desfazer   (religa as rotinas que este script desligou)
set -uo pipefail
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
ESTADO="$HOME/.config/nobel/modo-enxuto-desligadas.txt"
mkdir -p "$(dirname "$ESTADO")"
ok()    { printf '\033[1;32m✓ %s\033[0m\n' "$*"; }
aviso() { printf '\033[1;33m⚠ %s\033[0m\n' "$*"; }

MANTER=(
  "[time] Briefing e aprovações"
  "[time] Fila de recuperação"
  "[time] Follow-ups"
)
HAIKU="anthropic/claude-haiku-5-5"
AGENTES_HAIKU=(financeiro trafego social criativos vendedor atendimento prospector administrativo inteligencia revisor otimizador programador recuperacao sucesso parcerias)

lista_rotinas() {  # imprime "id<TAB>nome<TAB>ligada(1/0)" de todas as rotinas
  openclaw automations list --all --json 2>/dev/null | python3 -c '
import json, sys
try:
    dados = json.load(sys.stdin)
except Exception:
    sys.exit(0)
vistos = set()
def andar(x):
    if isinstance(x, dict):
        nome, jid = x.get("name"), x.get("id") or x.get("jobId")
        if isinstance(nome, str) and jid and jid not in vistos:
            vistos.add(jid)
            ligada = x.get("enabled")
            if ligada is None and isinstance(x.get("state"), dict):
                ligada = x["state"].get("enabled")
            sim = ligada in (True, None, 1, "true")
            print(jid + "\t" + nome + "\t" + ("1" if sim else "0"))
        for v in x.values(): andar(v)
    elif isinstance(x, list):
        for v in x: andar(v)
andar(dados)
'
}

if [[ "${1:-}" == "--desfazer" ]]; then
  [[ -f "$ESTADO" ]] || { aviso "Nada para desfazer."; exit 0; }
  while IFS=$'\t' read -r jid nome; do
    [[ -n "$jid" ]] && openclaw automations enable "$jid" >/dev/null && ok "religada: $nome"
  done < "$ESTADO"
  openclaw config unset agents.defaults.heartbeat >/dev/null 2>&1 || true
  openclaw config set plugins.entries.memory-core.config.dreaming.enabled true >/dev/null 2>&1 || true
  [[ -f "$HOME/.config/nobel/time-pausado" ]] || openclaw gateway restart >/dev/null 2>&1 || true
  rm -f "$ESTADO"; ok "Modo enxuto desfeito (os modelos continuam como estão)."
  exit 0
fi

echo "== 1/4 Desligando o que roda sozinho sem ninguém pedir =="
LISTA="$(lista_rotinas)"
# Versões novas do OpenClaw: o heartbeat virou a rotina "Proactive check" (a cada 30 min na conversa da Helena)
HB=0
while IFS=$'\t' read -r jid nome ligada; do
  [[ -z "$jid" ]] && continue
  if grep -qiE 'proactive check|heartbeat|verifica[çc][ãa]o proativa' <<<"$nome"; then
    HB=1
    if [[ "$ligada" == 1 ]]; then
      if openclaw automations disable "$jid" >/dev/null 2>&1; then
        printf '%s\t%s\n' "$jid" "$nome" >> "$ESTADO"; ok "heartbeat desligado: $nome (a Helena não é mais acordada a cada 30 min)"
      else
        aviso "não consegui desligar: $nome"
      fi
    else
      ok "heartbeat já estava desligado: $nome"
    fi
  fi
done <<<"$LISTA"
if [[ "$HB" == 0 ]]; then
  # Versões antigas: heartbeat ficava na configuração
  if openclaw config set agents.defaults.heartbeat '{"every":"0m"}' --strict-json >/dev/null 2>&1; then
    ok "heartbeat desligado (a Helena não é mais acordada a cada 30 min)"
  else
    ok "nenhum heartbeat ativo encontrado"
  fi
fi
openclaw config set plugins.entries.memory-core.config.dreaming.enabled false >/dev/null \
  && ok "dreaming desligado (sem faxina de memória de madrugada)" \
  || aviso "não consegui desligar o dreaming (pode não existir nesta versão)"

echo; echo "== 2/4 Rotinas do time =="
if [[ -z "$LISTA" ]]; then
  aviso "Não consegui ler as rotinas. Veja com: openclaw automations list --all"
else
  : > "$ESTADO.novo"
  while IFS=$'\t' read -r jid nome ligada; do
    [[ "$nome" == "[time]"* ]] || continue
    manter=0
    for m in "${MANTER[@]}"; do [[ "$nome" == "$m" ]] && manter=1; done
    if [[ "$manter" == 1 ]]; then
      if [[ "$ligada" == 0 ]]; then
        openclaw automations enable "$jid" >/dev/null 2>&1 && ok "religada: $nome" || aviso "não consegui religar: $nome"
      else
        ok "mantida: $nome"
      fi
    elif [[ "$ligada" == 1 ]]; then
      if openclaw automations disable "$jid" >/dev/null 2>&1; then
        printf '%s\t%s\n' "$jid" "$nome" >> "$ESTADO.novo"; ok "desligada: $nome"
      else
        aviso "não consegui desligar: $nome"
      fi
    fi
  done <<<"$LISTA"
  cat "$ESTADO.novo" >> "$ESTADO" 2>/dev/null; rm -f "$ESTADO.novo"
fi

OUTRAS="$(awk -F'\t' '$3==1 && $2 !~ /^\[time\]/ && tolower($2) !~ /proactive check|heartbeat/ {print "   • " $2}' <<<"$LISTA")"
if [[ -n "$OUTRAS" ]]; then
  echo "   Outras rotinas ligadas (não mexi; me mande esta lista se quiser revisar):"
  echo "$OUTRAS"
fi

echo; echo "== 3/4 Modelos =="
for id in "${AGENTES_HAIKU[@]}"; do
  openclaw config set "agents.entries.$id.model" "$HAIKU" >/dev/null 2>&1 || true
done
openclaw config set agents.defaults.thinkingDefault low >/dev/null 2>&1 || true
ok "todos no Haiku (o mais barato), menos a Helena; raciocínio no nível baixo"

echo; echo "== 4/4 Aplicando =="
if [[ -f "$HOME/.config/nobel/time-pausado" ]]; then
  ok "time pausado: não religuei os agentes (vale quando religar com scripts/pausar-time.sh --religar)"
else
  openclaw gateway restart >/dev/null 2>&1 && ok "sistema reiniciado (o WhatsApp volta em ~30 s)" || aviso "reinicie: openclaw gateway restart"
fi

cat <<'FIM'

✅ MODO ENXUTO LIGADO
  Continua: Rafa no WhatsApp, Helena quando você chama + briefing às 8h05, recuperação de checkout,
            vendas da Hotmart, números da Meta, alarme no celular e registro de conversas.
  Acompanhe o custo diário em console.anthropic.com (Usage) nos próximos 2 dias.
  Para voltar como estava: bash scripts/modo-enxuto.sh --desfazer
FIM
