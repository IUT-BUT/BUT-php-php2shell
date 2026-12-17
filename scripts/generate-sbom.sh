#!/usr/bin/env bash
# Génère le SBOM CycloneDX JSON de l'image construite avec Syft.
# Usage : scripts/generate-sbom.sh <image> [sortie]
set -euo pipefail
image="${1:?image requise}"
version="$(cat "$(dirname "$0")/../VERSION")"
commit="${CI_COMMIT_SHORT_SHA:-$(git rev-parse --short HEAD 2>/dev/null || echo local)}"
sortie="${2:-sbom-output/sbom-php2shell-${version}-${commit}.cdx.json}"
mkdir -p "$(dirname "$sortie")"
syft "$image" -o "cyclonedx-json=$sortie"
echo "SBOM : $sortie"
