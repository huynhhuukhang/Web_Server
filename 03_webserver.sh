#!/bin/bash
set -e
echo "=== [3] Cấu hình Nginx Web Server ==="
apt-get install -y nginx ufw

mkdir -p /var/www/lab
echo "<h1>Hello from Ubuntu Linux Server (web.lab.local)</h1>" > /var/www/lab/index.html

cat << NGINX > /etc/nginx/sites-available/lab.local
server {
    listen 80;
    server_name web.lab.local;
    root /var/www/lab;
    index index.html;
}
NGINX

ln -sf /etc/nginx/sites-available/lab.local /etc/nginx/sites-enabled/
rm -f /etc/nginx/sites-enabled/default
nginx -t
systemctl enable --now nginx
systemctl restart nginx

ufw allow 22/tcp && ufw allow 53 && ufw allow 67/udp && ufw allow 80/tcp
ufw --force enable
echo "-> Xong Web Server (http://web.lab.local)!"
