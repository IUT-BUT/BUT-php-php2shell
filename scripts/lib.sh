#!/usr/bin/env bash
# Fonctions communes aux scripts de vérification.
BASE_URL="${BASE_URL:-http://localhost:8080}"

ok()   { echo "ok   $*"; }
ko()   { echo "FAIL $*"; ECHECS=$((${ECHECS:-0} + 1)); }
json() { # json <clé> <document> : valeur d'une clé d'un JSON plat
  echo "$2" | grep -o "\"$1\":\"\?[^,\"}]*" | head -1 | sed "s/\"$1\":\"\?//"
}
wait_http() { # wait_http <url> : attend la disponibilité (30 s max)
  for _ in $(seq 1 30); do curl -fs -o /dev/null "$1" && return 0; sleep 1; done
  echo "Service indisponible : $1"; return 1
}
