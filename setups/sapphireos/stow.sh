#!/usr/bin/env bash
set -euo pipefail

PKG_DIR="$(cd "$(dirname "$0")" && pwd -P)"
STOW_ARGS=(-d "$(dirname "$PKG_DIR")" -t "$HOME" -R "$(basename "$PKG_DIR")")

# Real directories whose *children* are the fold points. They must already
# exist in $HOME; a link landing on one of them would swallow the whole dir.
CONTAINERS=(.config .local .local/share .local/bin)
is_container() { local c; for c in "${CONTAINERS[@]}"; do [ "$1" = "$c" ] && return 0; done; return 1; }

# Dry run: stow itself reports real-file/foreign-symlink conflicts and aborts.
plan="$(stow -n -v "${STOW_ARGS[@]}" 2>&1)" || { echo "$plan"; exit 1; }

problems="$(sed -n 's/^LINK: \(.*\) => .*/\1/p' <<<"$plan" | while read -r p; do
  if is_container "$p"; then
    echo "  ~/$p  (missing; would be linked whole, create it first)"; continue
  fi
  [ -e "$PKG_DIR/$p/.stow-atomic" ] && continue   # marked dir: one symlink intended
  if [ -d "$PKG_DIR/$p" ] && [ -n "$(find "$PKG_DIR/$p" -name .stow-atomic -print -quit)" ]; then
    echo "  ~/$p  (missing; would link above a .stow-atomic dir, create it first)"; continue
  fi
  parent="$(dirname "$p")"
  [ "$parent" = . ] || is_container "$parent" || echo "  ~/$parent  (real dir exists; would be unfolded)"
done | sort -u)"

if [ -n "$problems" ]; then
  echo "Refusing to stow:"; echo "$problems"
  echo "Fix those paths, then rerun."; exit 1
fi

stow -v "${STOW_ARGS[@]}"
echo "Stowed successfully."
