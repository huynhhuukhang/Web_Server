#!/usr/bin/env bash
set -euo pipefail

# Cấu hình qua biến môi trường khi chạy:
# SSH_PORT=22 ALLOW_SUBNETS="192.168.1.0/24" DRY_RUN=1 ./04_firewall_hardening.sh
SSH_PORT="${SSH_PORT:-22}"
ALLOW_SUBNETS="${ALLOW_SUBNETS:-}"
DRY_RUN="${DRY_RUN:-0}"
BACKUP_DIR="/var/backups/web_server_lab/firewall_$(date +%Y%m%d_%H%M%S)"

run_cmd() {
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "[FW][DRY-RUN] $*"
  else
    "$@"
  fi
}

echo "[FW] Bắt đầu cấu hình tường lửa (UFW)..."

if ! command -v ufw >/dev/null 2>&1; then
  echo "[FW] Đang cài đặt ufw..."
  run_cmd apt-get update -qq
  run_cmd env DEBIAN_FRONTEND=noninteractive apt-get install -y -qq ufw
fi

# 1. Backup trạng thái & rule hiện tại
if [[ "$DRY_RUN" -eq 0 ]]; then
  mkdir -p "$BACKUP_DIR"
  ufw status verbose > "${BACKUP_DIR}/ufw_status_before.txt" || true
  ufw show raw > "${BACKUP_DIR}/ufw_raw_before.txt" || true
  echo "[FW] Đã lưu backup cấu hình firewall tại: ${BACKUP_DIR}"
fi

# 2. Luôn mở SSH trước để tránh bị khóa kết nối từ xa
echo "[FW] Cho phép SSH trên cổng ${SSH_PORT}/tcp..."
run_cmd ufw limit "${SSH_PORT}/tcp" comment "SSH access"

# 3. Cho phép các dịch vụ hạ tầng phổ biến của lab (tuỳ chỉnh nếu cần)
# Mở DNS (53), HTTP (80), HTTPS (443)
run_cmd ufw allow 53/tcp comment "DNS TCP"
run_cmd ufw allow 53/udp comment "DNS UDP"
run_cmd ufw allow 80/tcp comment "HTTP"
run_cmd ufw allow 443/tcp comment "HTTPS"

# 4. Cho phép subnet nội bộ (nếu có truyền ALLOW_SUBNETS, ví dụ "192.168.10.0/24 10.0.0.0/8")
if [[ -n "$ALLOW_SUBNETS" ]]; then
  for net in $ALLOW_SUBNETS; do
    echo "[FW] Cho phép lưu lượng từ subnet: ${net}"
    run_cmd ufw allow from "$net" comment "Trusted subnet"
  done
fi

# 5. Chính sách mặc định: chặn incoming, cho phép outgoing
run_cmd ufw default deny incoming
run_cmd ufw default allow outgoing

# 6. Bật log ở mức low để theo dõi packet bị chặn mà không làm đầy ổ đĩa
run_cmd ufw logging low

# 7. Kích hoạt UFW
if [[ "$DRY_RUN" -eq 0 ]]; then
  ufw --force enable
  echo "[FW] Trạng thái UFW hiện tại:"
  ufw status verbose
else
  echo "[FW][DRY-RUN] Bỏ qua bước kích hoạt UFW thực tế."
fi
