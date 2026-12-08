#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

source config/kernel-source.env

mkdir -p "$(dirname "$KERNEL_DIR")"

if [[ ! -d "$KERNEL_DIR/.git" ]]; then
    echo "===== CLONE KERNEL SOURCE ====="
    git clone --branch "$KERNEL_BRANCH" --single-branch \
        "$KERNEL_REPO" "$KERNEL_DIR"
fi

cd "$KERNEL_DIR"

echo "===== FETCH PINNED COMMIT ====="
git fetch origin "$KERNEL_COMMIT"

git checkout --detach "$KERNEL_COMMIT"

echo "===== VERIFY KERNEL SOURCE ====="
test "$(git rev-parse HEAD)" = "$KERNEL_COMMIT"
git log -1 --oneline

echo "===== KERNEL SOURCE READY ====="
