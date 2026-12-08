#!/usr/bin/env bash
set -euo pipefail

echo "=== KIỂM TRA TỔNG QUAN HỆ THỐNG ==="
echo "Hostname : $(hostname)"
echo "IP Addr  : $(hostname -I 2>/dev/null || true)"
echo "Uptime   : $(uptime -p 2>/dev/null || uptime)"
echo "Disk (/) : $(df -h / | awk 'NR==2 {print $3 "/" $2 " (" $5 " used)"}')"
echo "Memory   : $(free -h | awk '/^Mem:/ {print $3 "/" $2}')"

echo ""
echo "=== TRẠNG THÁI DỊCH VỤ ==="
for svc in nginx bind9 dnsmasq isc-dhcp-server; do
  if systemctl list-unit-files "${svc}.service" >/dev/null 2>&1; then
    status="$(systemctl is-active "$svc" 2>/dev/null || true)"
    printf "  %-18s : %s\n" "$svc" "$status"
  fi
done

echo ""
echo "=== CỔNG ĐANG LẮNG NGHE (53, 67, 80, 443) ==="
if command -v ss >/dev/null 2>&1; then
  ss -tulpn 2>/dev/null | grep -E ':(53|67|80|443)\b' || echo "  Không có port nào trong danh sách đang mở."
fi
