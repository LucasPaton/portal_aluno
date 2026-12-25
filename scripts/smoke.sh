#!/usr/bin/env bash
# Teste de fumaça: login de cada perfil demo e conferência da página de destino.
# Uso: scripts/smoke.sh [url_base]   (padrão http://localhost:8080)
set -euo pipefail
BASE="${1:-http://localhost:8080}"
falhas=0

login() {
  local email="$1" destino="$2" texto="$3"
  local jar; jar="$(mktemp)"
  local token
  token="$(curl -fsS -c "$jar" "$BASE/view/formlogin.php" | sed -n 's/.*name="csrf" value="\([a-f0-9]*\)".*/\1/p' | head -1)"
  local final
  final="$(curl -sS -o /tmp/smoke_body -w '%{url_effective}' -b "$jar" -c "$jar" -L \
    --data-urlencode "operacao=login" --data-urlencode "csrf=$token" \
    --data-urlencode "email=$email" --data-urlencode "senha=demo123" \
    "$BASE/controller/controlador.php")"
  if [[ "$final" == *"$destino" ]] && grep -q "$texto" /tmp/smoke_body; then
    echo "OK    $email -> $destino"
  else
    echo "FALHA $email -> $final (esperado $destino contendo '$texto')"; falhas=$((falhas+1))
  fi
  rm -f "$jar"
}

login admin@demo.local     /view/admin/dashboard.php     "ADM-2026-0001"
login professor@demo.local /view/professor/dashboard.php "PROF-2026-0001"
login aluno@demo.local     /view/aluno/dashboard.php     "próximo do limite de faltas"

# (o Aluno Demo foi semeado com 80% do limite de faltas, então o alerta deve aparecer)

# Sem token CSRF o login precisa ser recusado
code="$(curl -s -o /dev/null -w '%{http_code}' --data "operacao=login&email=admin@demo.local&senha=demo123" "$BASE/controller/controlador.php")"
if [[ "$code" == "403" ]]; then echo "OK    login sem token CSRF recusado (403)"; else echo "FALHA login sem CSRF retornou $code"; falhas=$((falhas+1)); fi

exit "$falhas"
