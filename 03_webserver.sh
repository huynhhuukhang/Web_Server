#!/usr/bin/env bash
set -euo pipefail

# Cấu hình có thể đổi qua biến môi trường khi chạy:
# SERVER_NAME=lab.local DOC_ROOT=/var/www/lab.local ./03_webserver.sh
SERVER_NAME="${SERVER_NAME:-localhost}"
DOC_ROOT="${DOC_ROOT:-/var/www/${SERVER_NAME}}"
SITE_CONF="/etc/nginx/sites-available/${SERVER_NAME}"
SITE_ENABLED="/etc/nginx/sites-enabled/${SERVER_NAME}"
BACKUP_DIR="/var/backups/web_server_lab/$(date +%Y%m%d_%H%M%S)"

echo "[WEB] Cấu hình Nginx cho domain: ${SERVER_NAME}"

# 1. Cài Nginx nếu chưa có
if ! command -v nginx >/dev/null 2>&1; then
  echo "[WEB] Đang cài đặt nginx..."
  apt-get update -qq
  DEBIAN_FRONTEND=noninteractive apt-get install -y -qq nginx curl
fi

# 2. Backup cấu hình cũ nếu tồn tại
mkdir -p "$BACKUP_DIR"
if [[ -f "$SITE_CONF" ]]; then
  cp -a "$SITE_CONF" "${BACKUP_DIR}/"
  echo "[WEB] Đã backup cấu hình cũ tới ${BACKUP_DIR}"
fi

# 3. Tạo thư mục web & trang kiểm thử
mkdir -p "$DOC_ROOT"
cat > "${DOC_ROOT}/index.html" <<EOF
<!DOCTYPE html>
<html lang="vi">
<head>
  <meta charset="UTF-8" />
  <title>Web Server - ${SERVER_NAME}</title>
</head>
<body>
  <h1>Web Server đang hoạt động</h1>
  <p>Domain: <strong>${SERVER_NAME}</strong></p>
  <p>Host: <strong>$(hostname)</strong></p>
</body>
</html>
EOF

# 4. Ghi Virtual Host / Server Block
cat > "$SITE_CONF" <<EOF
server {
    listen 80;
    listen [::]:80;

    server_name ${SERVER_NAME};
    root ${DOC_ROOT};
    index index.html index.htm;

    access_log /var/log/nginx/${SERVER_NAME}_access.log;
    error_log  /var/log/nginx/${SERVER_NAME}_error.log;

    location / {
        try_files \$uri \$uri/ =404;
    }

    location /healthz {
        access_log off;
        add_header Content-Type text/plain;
        return 200 "ok\n";
    }
}
EOF

ln -sfn "$SITE_CONF" "$SITE_ENABLED"
rm -f /etc/nginx/sites-enabled/default

# 5. Mở port 80 nếu ufw đang bật
if command -v ufw >/dev/null 2>&1 && ufw status | grep -qi "Status: active"; then
  ufw allow "Nginx HTTP" >/dev/null || ufw allow 80/tcp >/dev/null
  echo "[WEB] Đã mở cổng 80 trên UFW."
fi

# 6. Kiểm tra cú pháp & reload/start dịch vụ
nginx -t
systemctl enable --now nginx
systemctl reload nginx

# 7. Kiểm tra phản hồi HTTP
HTTP_CODE="$(curl -s -o /dev/null -w "%{http_code}" "http://127.0.0.1/healthz" || true)"
echo "[WEB] /healthz HTTP status: ${HTTP_CODE}"
if [[ "$HTTP_CODE" != "200" ]]; then
  echo "[WEB] Cảnh báo: kiểm tra /healthz không trả về 200." >&2
  exit 1
fi

echo "[WEB] Hoàn tất cấu hình Web Server."
