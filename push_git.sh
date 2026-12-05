#!/usr/bin/env bash
# ==============================================================================
# Script: push_git.sh
# Description: Thêm tất cả thay đổi, commit và đẩy (push) code lên GitHub
#              cho repository Web_Server.
# ==============================================================================

set -e

# Đảm bảo đang đứng tại thư mục chứa script (thư mục gốc của repo)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

if ! command -v git &> /dev/null; then
    echo "Lỗi: git chưa được cài đặt."
    exit 1
fi

if [ ! -d ".git" ]; then
    echo "Lỗi: Thư mục hiện tại không phải là Git repository."
    exit 1
fi

# Nhập commit message (hoặc dùng thông điệp mặc định kèm thời gian)
DEFAULT_MSG="Update Web_Server scripts ($(date '+%Y-%m-%d %H:%M:%S'))"
COMMIT_MSG="${1:-$DEFAULT_MSG}"

if [ -z "$1" ]; then
    read -r -p "Nhập nội dung commit (Enter để dùng mặc định: '$DEFAULT_MSG'): " USER_MSG
    if [ -n "$USER_MSG" ]; then
        COMMIT_MSG="$USER_MSG"
    fi
fi

echo "1. Đang kiểm tra trạng thái file..."
git status -s

if [ -z "$(git status --porcelain)" ]; then
    echo "Không có thay đổi nào mới để commit."
    exit 0
fi

echo "2. Đang stage toàn bộ thay đổi (git add .)..."
git add .

echo "3. Đang commit với nội dung: '$COMMIT_MSG'..."
git commit -m "$COMMIT_MSG"

CURRENT_BRANCH=$(git branch --show-current)
echo "4. Đang đẩy code lên origin/$CURRENT_BRANCH..."
git push -u origin "$CURRENT_BRANCH"
