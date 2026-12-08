#!/usr/bin/env bash
# Pausa o time de IA (decisão do Matheus, 08/12/2026): zera o gasto com a Anthropic.
# Para:      todos os agentes (Rafa, Helena, Bia e os outros), todas as rotinas e o robô no WhatsApp do Rafa.
#            As mensagens continuam chegando no celular do número do Rafa, só que ninguém responde sozinho.
# Continua:  o que não usa IA e não gasta nada: vendas da Hotmart, números da Meta,
#            recebedor de avisos da Hotmart, backup diário e o alarme (só disco, Hotmart e Meta).
#
# Uso:      bash scripts/pausar-time.sh
# Religar:  bash scripts/pausar-time.sh --religar
set -uo pipefail
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
FLAG="$HOME/.config/nobel/time-pausado"
mkdir -p "$(dirname "$FLAG")"
ok()    { printf '\033[1;32m✓ %s\033[0m\n' "$*"; }
aviso() { printf '\033[1;33m⚠ %s\033[0m\n' "$*"; }

unidades() {  # serviços do OpenClaw instalados para este usuário (o gateway)
  systemctl --user list-unit-files --no-legend 2>/dev/null | awk '{print $1}' | grep -iE '^openclaw.*\.service$' || true
}
no_ar() { curl -s -m 5 -o /dev/null http://127.0.0.1:18789; }

if [[ "${1:-}" == "--religar" ]]; then
  echo "== Religando o time =="
  rm -f "$FLAG"
  UN="$(unidades)"
  if [[ -n "$UN" ]]; then
    for u in $UN; do systemctl --user enable "$u" >/dev/null 2>&1 || true; done
  else
    openclaw gateway install >/dev/null 2>&1 || openclaw gateway install --force >/dev/null 2>&1 || true
  fi
  openclaw gateway start >/dev/null 2>&1 || openclaw gateway restart >/dev/null 2>&1 || true
  for _ in $(seq 1 12); do no_ar && break; sleep 5; done
  if no_ar; then
    ok "time religado (o WhatsApp do Rafa volta em ~30 s)"
    echo "   Confira o WhatsApp com: openclaw channels status"
    echo "   Se aparecer desconectado, leia o QR de novo no celular do Rafa:"
    echo "   openclaw channels login --channel whatsapp --account comercial"
  else
    aviso "o sistema não subiu. Rode: openclaw gateway restart  e depois  openclaw gateway status"
  fi
  exit 0
fi

echo "== Pausando o time =="
touch "$FLAG"
openclaw gateway stop >/dev/null 2>&1 || true
UN="$(unidades)"
for u in $UN; do
  systemctl --user disable --now "$u" >/dev/null 2>&1 && ok "não liga mais sozinho (nem se a VPS reiniciar): $u"
done
sleep 3
if no_ar; then
  # ainda respondendo: tira o serviço de vez (o --religar instala de novo)
  openclaw gateway uninstall >/dev/null 2>&1 || true
  sleep 3
fi

if no_ar; then
  rm -f "$FLAG"   # continua no ar: o alarme segue vigiando normalmente
  aviso "o sistema dos agentes ainda está respondendo. Rode: openclaw gateway stop  e me mande o que aparecer."
  exit 1
fi
ok "time pausado: nenhum agente rodando, gasto com a Anthropic parado"

cat <<'FIM'

⏸  TIME PAUSADO
  Parado:    Rafa, Helena, Bia e todos os agentes; respostas automáticas no WhatsApp do Rafa.
             Mensagens novas chegam no celular do número do Rafa: alguém precisa olhar e responder à mão.
  Continua:  vendas da Hotmart, números da Meta, avisos da Hotmart, backup e alarme de disco (nada disso usa IA).
  Confira em 1 ou 2 dias, em console.anthropic.com (Usage), se o gasto zerou.
  Para religar: cd ~/time-ia && git pull && bash scripts/pausar-time.sh --religar
FIM
