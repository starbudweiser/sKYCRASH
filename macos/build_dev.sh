#!/bin/bash
# Version de développement : « sKYCRASH Dev.app » dans dev/work/build du projet (hors git), JAMAIS dans un dossier
# d'applications (~/Applications/Skyrim Tools…). Identifiant ….dev, données et Trousseau séparés de la version
# installée, pas de mise à jour automatique. Pour les essais pendant les itérations.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUT="$HERE/../dev/work/build"
mkdir -p "$OUT"
DEV=1 exec "$HERE/build_app.sh" "$OUT"
