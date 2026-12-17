#!/bin/sh
set -eu
PORT="${PORT:-10000}"
APP_ID="${APP_ID:?APP_ID is required}"
APP_ROUTE="${APP_ROUTE:-/api/stream}"

cat > /etc/svc/config.json <<EOF
{
  "log": {"loglevel": "warning"},
  "inbounds": [{
    "listen": "127.0.0.1",
    "port": 10001,
    "protocol": "vless",
    "settings": {"clients": [{"id": "$APP_ID"}], "decryption": "none"},
    "streamSettings": {"network": "ws", "wsSettings": {"path": "$APP_ROUTE"}}
  }],
  "outbounds": [{"protocol": "freedom", "tag": "direct"}]
}
EOF

cat > /etc/nginx/nginx.conf <<EOF
worker_processes 1;
pid /run/nginx/nginx.pid;
error_log /dev/stderr warn;
events { worker_connections 256; }
http {
  access_log off;
  server {
    listen $PORT;
    location = / { return 200 "ok\n"; }
    location $APP_ROUTE {
      proxy_pass http://127.0.0.1:10001;
      proxy_http_version 1.1;
      proxy_set_header Upgrade \$http_upgrade;
      proxy_set_header Connection "upgrade";
      proxy_set_header Host \$host;
      proxy_read_timeout 86400s;
    }
    location / { return 404; }
  }
}
EOF

/usr/local/bin/xray run -config /etc/svc/config.json &
exec nginx -c /etc/nginx/nginx.conf -g 'daemon off;'
