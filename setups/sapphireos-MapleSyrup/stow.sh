#!/usr/bin/env bash
set -euo pipefail

PKG_DIR="$(cd "$(dirname "$0")" && pwd)"
STOW_ARGS=(-d "$(dirname "$PKG_DIR")" -t "$HOME" --ignore='stow\.sh' -R "$(basename "$PKG_DIR")")

# Dry run: stow itself reports real-file/foreign-symlink conflicts and aborts.
plan="$(stow -n -v "${STOW_ARGS[@]}" 2>&1)" || { echo "$plan"; exit 1; }

# Stow silently descends into real dirs. A link nested deeper than ~/.config/<x>
# means some directory was split open instead of folded.
unfolded="$(sed -n 's/^LINK: \(.*\) => .*/\1/p' <<<"$plan" | while read -r p; do
  case "$(dirname "$p")" in .|.config) ;; *) echo "  ~/$(dirname "$p")" ;; esac
done | sort -u)"
if [ -n "$unfolded" ]; then
  echo "Directories would be unfolded (a real dir already exists):"; echo "$unfolded"
  echo "Move or remove those parent directories, then rerun."; exit 1
fi

stow -v "${STOW_ARGS[@]}"
echo "Stowed successfully."
