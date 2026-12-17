#!/usr/bin/env bash
# Vérifie la remédiation : PHP corrigé, php.ini chargé, erreurs masquées dans HTTP mais journalisées.
# Succès sur une branche corrigée, échec sur main.
. "$(dirname "$0")/lib.sh"
ECHECS=0
wait_http "$BASE_URL/version" || exit 1
v="$(curl -s "$BASE_URL/version")"
echo "runtime : $v"

php="$(json php "$v")"; major="$(json php_major "$v")"; minor="$(echo "$php" | cut -d. -f2)"; patch="$(echo "$php" | cut -d. -f3 | grep -o '^[0-9]*')"
# Versions minimales corrigées (enregistrement CVE, ChangeLog php.net)
case "$major.$minor" in
  8.2) min=35 ;; 8.3) min=36 ;; 8.4) min=27 ;; 8.5) min=12 ;; 8.*) min=0 ;; *) min=999 ;;
esac
if [ "$major" = 8 ] && [ "$patch" -ge "$min" ]; then ok "PHP $php corrigé (>= $major.$minor.$min)"; else ko "PHP $php non corrigé"; fi

echo "$(json ini_file "$v")|$(json ini_scanned "$v")" | grep -q "99-production.ini" && ok "docker/php.ini chargé (99-production.ini)" || ko "99-production.ini non chargé"
de="$(json display_errors "$v")"
case "$de" in ""|0|Off|off|stderr) ok "display_errors désactivé ($de)" ;; *) ko "display_errors = $de" ;; esac
[ "$(json log_errors "$v")" = 1 ] && ok "log_errors actif" || ko "log_errors inactif"
[ "$(json error_reporting "$v")" = "$(json e_all "$v")" ] && ok "error_reporting = E_ALL ($(json e_all "$v"))" || ko "error_reporting != E_ALL"
exit "$ECHECS"
