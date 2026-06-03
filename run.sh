#!/bin/bash
# run.sh — orquestador: genera video, sirve HTTP, corre prueba, limpia
set -e
DIR="$(cd "$(dirname "$0")" && pwd)"

cleanup() {
  echo "=== Limpiando ==="
  kill $FF_PID $FRAME_PID $HTTP_PID 2>/dev/null || true
  agent-browser close 2>/dev/null || true
  rm -f "$DIR"/*.png
}
trap cleanup EXIT

cd "$DIR"

echo "=== Generando video (HLS con sliding window) ==="
mkdir -p clock
rm -f clock/seg-*.ts clock/live.m3u8 clock/frame.png

# FFmpeg genera segmentos HLS — este es el sistema bajo prueba
ffmpeg -y -f lavfi -i "color=c=white:s=640x384:r=1:d=10" \
  -vf "hue=H=6*t,drawtext=text='%{localtime\:%T}':fontsize=96:fontcolor=black:x=(w-text_w)/2:y=(h-text_h)/2" \
  -f segment -segment_time 2 -segment_list_size 5 \
  -segment_list "$DIR/clock/live.m3u8" -segment_wrap 10 \
  "$DIR/clock/seg-%03d.ts" &
FF_PID=$!

# Loop que extrae un frame del segmento más reciente cada 3s
(
  while true; do
    sleep 3
    ffmpeg -y -i "$DIR/clock/live.m3u8" -vframes 1 "$DIR/clock/frame.png" 2>/dev/null || true
  done
) &
FRAME_PID=$!

echo "=== Sirviendo HTTP en puerto 8080 ==="
cd "$DIR/clock"
python3.12 -m http.server 8080 &
HTTP_PID=$!

cd "$DIR"

echo "=== Esperando frame inicial ==="
for i in $(seq 1 15); do
  if [ -f clock/frame.png ]; then
    echo "  Frame listo después de ${i}s"
    break
  fi
  sleep 1
done

if [ ! -f clock/frame.png ]; then
  echo "❌ No se generó frame"
  exit 1
fi

echo ""
echo "=== Ejecutando prueba visual ==="
bash "$DIR/test.sh"
echo ""
echo "=== Todo listo ==="
