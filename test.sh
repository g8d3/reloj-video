#!/bin/bash
# test.sh — abre browser, captura pantalla, analiza con visión, verifica avance
set -e
DIR="$(cd "$(dirname "$0")" && pwd)"

echo "=== Abriendo browser ==="
agent-browser open http://localhost:8080 || true
echo "  Esperando que cargue video..."
sleep 8

echo "=== Screenshot 1 ==="
agent-browser screenshot "$DIR/shot1.png"
ls -la "$DIR/shot1.png"

echo "=== Analizando con visión ==="
RESULT1=$("$DIR/vision.sh" "$DIR/shot1.png")
echo "  → $RESULT1"

VISIBLE1=$(echo "$RESULT1" | python3.12 -c "import sys,json; print(json.load(sys.stdin)['visible'])")
COLOR1=$(echo "$RESULT1"   | python3.12 -c "import sys,json; print(json.load(sys.stdin)['color'])")
TIME1=$(echo "$RESULT1"    | python3.12 -c "import sys,json; print(json.load(sys.stdin)['time'])")

if [ "$VISIBLE1" != "True" ]; then
  echo "❌ Reloj no visible en shot1"
  exit 1
fi
echo "✅ Reloj visible | color=$COLOR1 | hora=$TIME1"

echo ""
echo "=== Esperando 5s para verificar avance ==="
sleep 5

echo "=== Screenshot 2 ==="
agent-browser screenshot "$DIR/shot2.png"

echo "=== Analizando con visión ==="
RESULT2=$("$DIR/vision.sh" "$DIR/shot2.png")
echo "  → $RESULT2"

VISIBLE2=$(echo "$RESULT2" | python3.12 -c "import sys,json; print(json.load(sys.stdin)['visible'])")
COLOR2=$(echo "$RESULT2"   | python3.12 -c "import sys,json; print(json.load(sys.stdin)['color'])")
TIME2=$(echo "$RESULT2"    | python3.12 -c "import sys,json; print(json.load(sys.stdin)['time'])")

if [ "$VISIBLE2" != "True" ]; then
  echo "❌ Reloj no visible en shot2"
  exit 1
fi
echo "✅ Reloj visible | color=$COLOR2 | hora=$TIME2"

if [ "$TIME1" = "$TIME2" ]; then
  echo "❌ La hora no avanzó (seguía en $TIME1)"
  exit 1
fi
echo "✅ Hora avanzó: $TIME1 → $TIME2"

if [ "$COLOR1" != "$COLOR2" ]; then
  echo "✅ Color cambió: $COLOR1 → $COLOR2"
else
  echo "ℹ️  Color se mantuvo (puede pasar si no rotó lo suficiente)"
fi

echo ""
echo "=== Prueba superada ==="
