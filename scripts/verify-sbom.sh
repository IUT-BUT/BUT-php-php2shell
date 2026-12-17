#!/usr/bin/env bash
# Vérifie le SBOM CycloneDX : version de PHP déclarée et cohérence avec l'état attendu.
# Usage : scripts/verify-sbom.sh <sbom.cdx.json> <vulnerable|remediated>
set -uo pipefail
sbom="${1:?SBOM requis}"; attendu="${2:?vulnerable|remediated}"
[ -s "$sbom" ] || { echo "FAIL SBOM absent ou vide : $sbom"; exit 1; }
grep -q '"bomFormat": *"CycloneDX"' "$sbom" && echo "ok   format CycloneDX" || { echo "FAIL format CycloneDX"; exit 1; }
php="$(grep -o 'pkg:generic/php@[0-9][0-9.]*' "$sbom" | head -1 | sed 's/.*@//')"
[ -n "$php" ] || { echo "FAIL PHP absent du SBOM"; exit 1; }
echo "ok   PHP dans le SBOM : $php"
major="${php%%.*}"
case "$attendu" in
  vulnerable) [ "$major" -lt 8 ] && echo "ok   état vulnérable (PHP $php)" || { echo "FAIL PHP $php n'est pas l'état vulnérable"; exit 1; } ;;
  remediated) [ "$major" -ge 8 ] && echo "ok   PHP $php (migration vers PHP 8)" || { echo "FAIL PHP $php toujours en version 7"; exit 1; } ;;
  *) echo "mode inconnu : $attendu"; exit 2 ;;
esac
