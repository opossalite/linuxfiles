#!/usr/bin/env bash
set -euo pipefail

PKG_DIR="$(cd "$(dirname "$0")" && pwd -P)"
stow -v -D -d "$(dirname "$PKG_DIR")" -t "$HOME" "$(basename "$PKG_DIR")"

# Catch links stow -D skipped (e.g. made under an older ignore list).
left="$(find "$HOME" -maxdepth 4 -path "$PKG_DIR" -prune -o -type l -print 2>/dev/null |
  while read -r l; do
    case "$(readlink -m "$l")" in "$PKG_DIR"/*) echo "  $l" ;; esac
  done)"
if [ -n "$left" ]; then
  echo "Still pointing into $PKG_DIR:"; echo "$left"; exit 1
fi
echo "Unstowed cleanly."
