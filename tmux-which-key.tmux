#!/usr/bin/env bash
# tpm entrypoint for tmux-which-key.
set -euo pipefail

CURRENT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

tmux_get() {
  local val
  val="$(tmux show-option -gqv "$1")"
  [ -n "$val" ] && echo "$val" || echo "$2"
}

keys="$(tmux_get '@which-key-key' '?')"
width="$(tmux_get '@which-key-width' '80%')"
height="$(tmux_get '@which-key-height' '80%')"
table="$(tmux_get '@which-key-table' 'prefix')"
action="$(tmux_get '@which-key-enter-action' 'exec')"

# @which-key-key may list several keys (whitespace-separated); bind them all.
for key in $keys; do
  tmux bind-key -N "which-key: searchable key bindings" "$key" \
    display-popup -w "$width" -h "$height" -E \
    "WHICH_KEY_ENTER_ACTION='$action' '$CURRENT_DIR/scripts/which-key.sh' '$table'"
done
