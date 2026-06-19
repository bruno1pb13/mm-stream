#!/bin/bash
set -e

MM_URL="${MM_URL:-http://magicmirror:8080}"
RESOLUTION="${RESOLUTION:-1280x720}"
FRAMERATE="${FRAMERATE:-5}"
BITRATE="${BITRATE:-800k}"

# nginx para servir o HLS
cat > /etc/nginx/sites-enabled/default << 'EOF'
server {
    listen 8888;
    root /tmp/hls;

    location / {
        add_header Cache-Control no-cache;
        add_header Access-Control-Allow-Origin *;
        types {
            application/vnd.apple.mpegurl m3u8;
            video/mp2t ts;
        }
    }
}
EOF

mkdir -p /tmp/hls
nginx

# Display virtual
Xvfb :99 -screen 0 "${RESOLUTION}x24" -nolisten tcp &
sleep 2

# Chromium apontando para o MagicMirror
DISPLAY=:99 chromium \
    --no-sandbox \
    --disable-gpu \
    --disable-dev-shm-usage \
    --disable-extensions \
    --kiosk \
    --window-size="${RESOLUTION/x*/},${RESOLUTION/*x/}" \
    --window-position=0,0 \
    "$MM_URL" &

# Aguarda o Chromium renderizar
sleep 8

echo "Streaming $MM_URL → HLS em :8888/live.m3u8"

exec ffmpeg -loglevel warning \
    -f x11grab -draw_mouse 0 -r "$FRAMERATE" -s "$RESOLUTION" -i :99.0 \
    -c:v libx264 -preset ultrafast \
    -pix_fmt yuv420p \
    -b:v "$BITRATE" \
    -g "$((FRAMERATE * 2))" \
    -f hls \
    -hls_time 2 \
    -hls_list_size 3 \
    -hls_flags delete_segments \
    /tmp/hls/live.m3u8
