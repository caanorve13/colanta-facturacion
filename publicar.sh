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
sed -i '' -E "s/var VERSION=\"[^\"]+\"/var VERSION=\"$v\"/" index.html ruta.html
git add index.html ruta.html probar.js publicar.sh
git commit -qm "$1" -m "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>"
git push -q
for i in $(seq 1 24); do
  n=0; for p in index.html ruta.html; do curl -fsS -m 10 "https://caanorve13.github.io/colanta-facturacion/$p?x=$RANDOM" 2>/dev/null | grep -q "$v" && n=$((n+1)) || true; done
  [ $n = 2 ] && { echo "PUBLICADO $v"; exit 0; }; sleep 4
done
echo "Subido, pero GitHub todavía no muestra $v"; exit 1
