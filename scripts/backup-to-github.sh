#!/usr/bin/env bash
set -euo pipefail

ROOT="$(git rev-parse --show-toplevel)"
cd "$ROOT"

BRANCH="$(git branch --show-current)"
MESSAGE="${1:-Backup project source}"

if [[ -z "$BRANCH" ]]; then
    echo "ERROR: Không xác định được branch."
    exit 1
fi

echo "===== CHECK GIT STATUS ====="
git status --short

git add -A

if git diff --cached --quiet; then
    echo "Không có thay đổi cần backup."
    exit 0
fi

echo "===== CHECK LARGE FILES ====="
while IFS= read -r FILE; do
    if [[ -f "$FILE" ]]; then
        SIZE=$(stat -c%s "$FILE")
        if (( SIZE > 90000000 )); then
            echo "ERROR: File lớn hơn 90 MB: $FILE"
            echo "Đã dừng để tránh Push file quá lớn."
            exit 1
        fi
    fi
done < <(git diff --cached --name-only)

echo "===== COMMIT ====="
git commit -m "$MESSAGE"

echo "===== PUSH TO GITHUB ====="
git push -u origin "$BRANCH"

echo "===== BACKUP COMPLETE ====="
