#!/usr/bin/env bash
set -euo pipefail

PATCH_DIR="$(cd "$(dirname "$0")" && pwd)"
TOP_DIR="$(cd "$PATCH_DIR/../../../.." && pwd)"

apply_dir() {
    local repo_rel="$1"
    local patch_sub="$2"
    local repo_dir="$TOP_DIR/$repo_rel"

    for p in "$PATCH_DIR/$patch_sub"/*.patch; do
        [ -f "$p" ] || continue
        local subj
        subj="$(sed -n 's/^Subject: \[PATCH[^]]*\] //p' "$p" | head -n1)"
        if git -C "$repo_dir" log -n 20 --format='%s' | grep -Fxq "$subj"; then
            echo "[SKIP] Already applied in $repo_rel: $subj"
        else
            echo "[APPLY] $repo_rel <- $(basename "$p")"
            git -C "$repo_dir" am "$p"
        fi
    done
}

apply_dir "frameworks/av" "frameworks-av"
apply_dir "frameworks/base" "frameworks-base"
