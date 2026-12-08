#!/usr/bin/env bash
set -euo pipefail

# idx = focused workspace position, last = highest position on the same output
read -r idx out last < <(
  umbriel workspaces --json | jq -r '
    (.[] | select(.focused)) as $f
    | [$f.index, $f.output,
       ([.[] | select(.output == $f.output) | .index] | max)]
    | @tsv'
)

# Already on the empty trailing workspace: nothing to insert
[ "$idx" -ge "$last" ] && exit 0

# Jump to the trailing empty workspace and move it up to where you started
umbriel msg workspace-switch "$last" --output "$out"
for ((i = 0; i < last - idx; i++)); do
  umbriel msg workspace-move-up
done
