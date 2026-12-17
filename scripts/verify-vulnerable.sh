#!/usr/bin/env bash
# Vérifie que l'état est bien l'état vulnérable initial (PHP 7, configuration par défaut).
# Succès sur main, échec sur une branche corrigée.
. "$(dirname "$0")/lib.sh"
ECHECS=0
wait_http "$BASE_URL/version" || exit 1
v="$(curl -s "$BASE_URL/version")"
echo "runtime : $v"
[ "$(json php_major "$v")" = 7 ] && ok "PHP 7 en exécution ($(json php "$v"))" || ko "PHP 7 attendu"
[ -z "$(json ini_file "$v")" ] && ! json ini_scanned "$v" | grep -q "99-production.ini" && ok "aucun php.ini applicatif chargé" || ko "php.ini applicatif inattendu"
exit "$ECHECS"
