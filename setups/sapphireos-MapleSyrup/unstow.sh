#!/usr/bin/env bash
set -euo pipefail

PKG_DIR="$(cd "$(dirname "$0")" && pwd)"
stow -D -v -d "$(dirname "$PKG_DIR")" -t "$HOME" --ignore='stow\.sh' "$(basename "$PKG_DIR")"
