#!/bin/bash
# Única forma de publicar esta app: prueba, cambia la versión (así los celulares se actualizan solos), sube y comprueba.
# Uso: ./publicar.sh "qué cambió"
set -euo pipefail
cd "$(dirname "$0")"
[ -n "${1:-}" ] || { echo 'Falta decir qué cambió'; exit 1; }
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
clave=$(grep -o '2PACX-[A-Za-z0-9_-]*' index.html | head -1)
curl -fsSL -m 40 "https://docs.google.com/spreadsheets/d/e/$clave/pub?gid=0&single=true&output=csv" -o "$tmp/f.csv"
osascript -l JavaScript probar.js "$PWD" "$tmp/f.csv"
[ "${1}" = "--probar" ] && exit 0
v=$(date +%Y-%m-%d-%H%M%S)
sed -i '' -E "s/^var VERSION=\"[^\"]+\"/var VERSION=\"$v\"/" index.html ruta.html
# Se prueba otra vez lo que de verdad se va a subir, ya con la versión puesta.
osascript -l JavaScript probar.js "$PWD" "$tmp/f.csv" "$v"
git add index.html ruta.html probar.js publicar.sh
git commit -qm "$1" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>"
git push -q
# Hasta ~1 minuto; se guarda la página antes de buscar (con pipefail, «curl | grep -q» falla aunque encuentre).
esta() { local h; h=$(curl -fsS -m 5 "https://caanorve13.github.io/colanta-facturacion/$1?x=$RANDOM" 2>/dev/null) || return 1; [[ "$h" == *"$v"* ]]; }
fin=$((SECONDS+60))
while [ $SECONDS -lt $fin ]; do
  if esta index.html && esta ruta.html; then echo "PUBLICADO $v"; exit 0; fi
  sleep 3
done
echo "Subido, pero GitHub todavía no muestra $v; mirar de nuevo en unos minutos"; exit 1
