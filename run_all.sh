#!/bin/bash
set -e
DIR="$(cd "$(dirname "$0")" && pwd)"
bash "$DIR/01_ip_dhcp.sh"
bash "$DIR/02_dns.sh"
bash "$DIR/03_webserver.sh"
echo "=== HOÀN TẤT TOÀN BỘ DỊCH VỤ ==="
