#!/usr/bin/env bash
# Tests HTTP d'intégration et de non-régression de la page.
# Usage : BASE_URL=http://localhost:8080 [APACHE_LOG=/tmp/apache.log] scripts/test-http.sh
. "$(dirname "$0")/lib.sh"
ECHECS=0
wait_http "$BASE_URL/health" || exit 1

# --- Intégration : points d'accès ---
[ "$(curl -s -o /dev/null -w '%{http_code}' "$BASE_URL/health")" = 200 ] && ok "/health 200" || ko "/health 200"
[ "$(curl -s "$BASE_URL/health" | tr -d '\r\n')" = ok ] && ok "/health = ok" || ko "/health = ok"
version="$(curl -s "$BASE_URL/version")"
echo "$version" | grep -Eq '"php":"[0-9]+\.[0-9]+\.[0-9]+' && ok "/version contient la version PHP" || ko "/version contient la version PHP"

# --- Non-régression : page HTML ---
tmp=".page.$$.html"
code="$(curl -s -o "$tmp" -w '%{http_code}' "$BASE_URL/")"
[ "$code" = 200 ] && ok "page 200" || ko "page $code"
[ -s "$tmp" ] && ok "page non vide" || ko "page vide"
check() { grep -q "$1" "$tmp" && ok "présent : $2" || ko "présent : $2"; }
absent() { grep -Eqi "$1" "$tmp" && ko "absent : $2" || ok "absent : $2"; }
check '<title>PHP2Shell' "titre"
check 'id="titre"' "h1"
check 'CVE-2026-109618' "CVE-2026-109618"
check 'CVE-2026-109619' "CVE-2026-109619"
check 'id="php-version">[0-9]' "version PHP affichée"
check 'id="php-ini"' "ligne php.ini"
check 'Corrigée à partir de : 8.2.35' "versions corrigées"
check 'Score CVSS : <strong>9.2' "score 9.2"
check '(critique)' "niveau critique"
check '(inconnu)' "niveau inconnu pour N/A"
check 'Résumé non disponible' "résumé absent géré"
absent '(Warning|Notice|Deprecated|Fatal error|Parse error|Strict Standards)' "messages PHP"
absent 'Stack trace|Traceback' "stack trace"
absent 'undefined' "undefined"
absent '\[object Object\]' "[object Object]"
absent 'Internal Server Error' "erreur serveur"
# La page affichée doit être cohérente avec /version
v_page="$(grep -o 'id="php-version">[^<]*' "$tmp" | sed 's/.*>//')"
v_json="$(json php "$version")"
[ "$v_page" = "$v_json" ] && ok "version page = /version ($v_json)" || ko "version page ($v_page) != /version ($v_json)"
rm -f "$tmp"

# --- Logs du conteneur (distincts de la réponse HTTP) ---
if [ -n "${APACHE_LOG:-}" ]; then
  if grep -Eq 'PHP (Warning|Notice|Deprecated|Fatal error|Parse error)' "$APACHE_LOG"; then
    ko "logs : erreurs PHP présentes"; grep -E 'PHP (Warning|Notice|Deprecated|Fatal error|Parse error)' "$APACHE_LOG" | head -5
  else
    ok "logs : aucune erreur PHP"
  fi
fi

echo; [ "$ECHECS" -eq 0 ] && echo "Tous les tests HTTP passent" || echo "$ECHECS échec(s)"
exit "$ECHECS"
