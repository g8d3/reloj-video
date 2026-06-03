#!/bin/bash
# ver.sh — inicia el generador y el servidor HTTP
set -e
DIR="$(cd "$(dirname "$0")" && pwd)"
trap 'kill $(jobs -p) 2>/dev/null' EXIT

mkdir -p "$DIR/clock"

echo "=== Generando video (1fps, sliding window 10s) ==="
bash "$DIR/generar.sh" &

echo "=== Sirviendo en http://localhost:8080 ==="
cd "$DIR/clock"
python3.12 -m http.server 8080
