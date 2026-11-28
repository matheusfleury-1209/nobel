#!/usr/bin/env bash
# Atendimento humano: tira uma conversa do Rafa (ele para de responder aquele número) e devolve depois.
# Funciona por regra de encaminhamento (binding): as mensagens desse número vão para o agente "silencio",
# que nunca responde (NO_REPLY). Assim só a pessoa da equipe fala com o cliente, pelo celular do Rafa.
#
#   bash scripts/atendimento-humano.sh assumir 62 99999-9999
#   bash scripts/atendimento-humano.sh devolver 62 99999-9999
#   bash scripts/atendimento-humano.sh listar
# Opção --agendar-reinicio: reinicia o sistema 10 s depois, em segundo plano (para a Helena poder responder antes).
set -euo pipefail
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OPENCLAW_HOME="${OPENCLAW_HOME:-$HOME/.openclaw}"
EMPRESA_DIR="${EMPRESA_DIR:-$OPENCLAW_HOME/empresa}"
LISTA="$EMPRESA_DIR/vendas/atendimento-humano.csv"
CONTA="${CONTA:-comercial}"
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
erro() { printf '❌ %s\n' "$*" >&2; exit 1; }

ACAO="${1:-}"; shift || true
AGENDAR=0
ARGS=()
for a in "$@"; do [[ "$a" == "--agendar-reinicio" ]] && AGENDAR=1 || ARGS+=("$a"); done
NUM="${ARGS[*]:-}"

mkdir -p "$(dirname "$LISTA")"
[[ -f "$LISTA" ]] || echo "telefone,desde,observacao" > "$LISTA"

if [[ "$ACAO" == "listar" ]]; then
  echo "Conversas com atendimento humano (o Rafa não responde):"
  tail -n +2 "$LISTA" | sed 's/^/  /' | grep . || echo "  (nenhuma)"
  exit 0
fi
[[ "$ACAO" == "assumir" || "$ACAO" == "devolver" ]] || erro "Use: assumir <número> | devolver <número> | listar"

dig="$(tr -cd '0-9' <<<"$NUM")"
[[ "$dig" == 55* && ${#dig} -ge 12 ]] || dig="55$dig"
[[ ${#dig} -eq 12 || ${#dig} -eq 13 ]] || erro "Número inválido: $NUM"
if [[ ${#dig} -eq 13 ]]; then COM9="+$dig"; SEM9="+${dig:0:4}${dig:5}"; else SEM9="+$dig"; COM9="+${dig:0:4}9${dig:4}"; fi

# 1) Agente "silencio" (criado uma vez): recebe e nunca responde
WS="$OPENCLAW_HOME/workspace-silencio"
if ! openclaw agents list 2>/dev/null | grep -qw silencio; then
  mkdir -p "$WS"
  cat > "$WS/AGENTS.md" <<'EOF'
# Silêncio (atendimento humano)
Esta conversa está com uma pessoa da equipe do Instituto Nobel. Você NUNCA responde ao cliente.
Sua resposta final deve ser exatamente, sem mais nada:
NO_REPLY
EOF
  printf -- '- **Name:** Silêncio\n- **Role:** pausa do Rafa durante atendimento humano\n' > "$WS/IDENTITY.md"
  openclaw agents add silencio --workspace "$WS" --model anthropic/claude-haiku-5-5 --non-interactive >/dev/null \
    || openclaw agents add silencio --workspace "$WS" --non-interactive >/dev/null
  openclaw config set agents.entries.silencio.tools \
    '{"deny":["exec","apply_patch","browser","canvas","nodes","cron","message","sessions_send","write","edit"]}' --strict-json >/dev/null 2>&1 || true
fi

# 2) Regras de encaminhamento: tira/coloca o número no agente silencio
ATUAL="$(openclaw config get bindings --json 2>/dev/null || openclaw config get bindings 2>/dev/null || true)"
NOVO="$(ACAO="$ACAO" COM9="$COM9" SEM9="$SEM9" CONTA="$CONTA" python3 -c '
import json, os, sys
try:
    atual = json.loads(sys.stdin.read() or "[]")
except Exception:
    sys.exit(2)
if isinstance(atual, dict) and "bindings" in atual:
    atual = atual["bindings"]
alvos = {os.environ["COM9"], os.environ["SEM9"]}
resto = [b for b in atual if not (b.get("agentId") == "silencio" and ((b.get("match") or {}).get("peer") or {}).get("id") in alvos)]
if os.environ["ACAO"] == "assumir":
    resto = [{"agentId": "silencio", "match": {"channel": "whatsapp", "accountId": os.environ["CONTA"],
              "peer": {"kind": "direct", "id": n}}} for n in sorted(alvos)] + resto
geral = [b for b in resto if not (b.get("match") or {}).get("peer")]
esp = [b for b in resto if (b.get("match") or {}).get("peer")]
print(json.dumps(esp + geral))
' <<<"$ATUAL")" || erro "Não consegui ler as regras atuais (openclaw config get bindings)."
grep -q '"vendedor"' <<<"$NOVO" || erro "A regra do Rafa sumiu na montagem; nada foi mudado."
openclaw config set bindings "$NOVO" --strict-json >/dev/null

# 3) Lista para o time saber
AGORA="$(date '+%Y-%m-%d %H:%M')"
python3 - "$LISTA" "$ACAO" "$COM9" "$AGORA" <<'PY'
import csv, sys
arq, acao, tel, agora = sys.argv[1:5]
with open(arq, encoding="utf-8") as f:
    linhas = [l for l in csv.DictReader(f) if l.get("telefone") != tel]
if acao == "assumir":
    linhas.append({"telefone": tel, "desde": agora, "observacao": "atendimento humano: o Rafa não responde"})
with open(arq, "w", encoding="utf-8", newline="") as f:
    w = csv.DictWriter(f, fieldnames=["telefone", "desde", "observacao"]); w.writeheader(); w.writerows(linhas)
PY

# 4) Aplica (reinicia o sistema; o WhatsApp reconecta sozinho em ~20 s)
if [[ "$AGENDAR" == "1" ]]; then
  # fora do grupo de processos de quem chamou, para não morrer junto quando a Helena terminar
  if ! systemd-run --user --quiet --on-active=10 --setenv=PATH="$PATH" "$(command -v openclaw)" gateway restart >/dev/null 2>&1; then
    setsid nohup bash -c 'sleep 10; openclaw gateway restart' >/dev/null 2>&1 < /dev/null &
  fi
else
  openclaw gateway restart >/dev/null 2>&1 || true
fi

if [[ "$ACAO" == "assumir" ]]; then
  echo "✅ Conversa com $COM9 está com você: o Rafa para de responder esse número em até 30 s."
  echo "   Para devolver ao Rafa: bash scripts/atendimento-humano.sh devolver $COM9"
else
  echo "✅ Conversa com $COM9 devolvida ao Rafa: ele volta a responder as próximas mensagens."
fi
