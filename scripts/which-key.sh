#!/usr/bin/env bash
# which-key style overview of tmux key bindings (built-in + custom + plugin),
# searchable via fzf in a popup. Shows the bind note (-N) when present,
# otherwise a trimmed command string.
#
# Usage: which-key.sh [table]   (table defaults to "prefix")
set -euo pipefail

table="${1:-prefix}"

if ! command -v fzf >/dev/null 2>&1; then
  echo "tmux-which-key: fzf is required but not found in PATH." >&2
  read -r -p "Press enter to close..." _ || true
  exit 1
fi

action="${WHICH_KEY_ENTER_ACTION:-buffer}" # buffer | send

{
  # Section 1: keys that have a -N note  ->  "N<TAB>KEY<TAB>NOTE"
  tmux list-keys -N -T "$table" | sed 's/^\([^ ]*\) */N\t\1\t/'

  # Section 2: every bind in the table   ->  "B<TAB>KEY<TAB>COMMAND"
  tmux list-keys -T "$table" \
    | awk '{
        for (i = 1; i <= NF; i++) if ($i == "-T") { ti = i; break }
        k = $(ti + 2); gsub(/^"|"$/, "", k)
        for (i = 1; i <= ti + 2; i++) $i = ""
        sub(/^ +/, ""); gsub(/\t/, " "); gsub(/  +/, " ")
        print "B\t" k "\t" $0
      }'
} | awk -F'\t' '
    $1 == "N" { note[$2] = $3; next }
    $1 == "B" {
      k = $2
      if (k in note) { tag = "·"; d = note[k] }
      else           { tag = "»"; d = substr($3, 1, 90) }
      printf "%-7s %s  %s\n", k, tag, d
    }
  ' \
  | sort -f \
  | fzf --ansi --no-sort --reverse \
        --prompt="${table}+ " \
        --header="·=described  »=raw command · ENTER runs the binding · ESC closes" \
  | { read -r line || true
      k="${line%% *}"
      [ -z "${k:-}" ] && exit 0

      case "$action" in
        send)
          tmux send-keys "$k" 2>/dev/null || true
          ;;
        buffer)
          tmux set-buffer -- "$k" 2>/dev/null || true
          tmux display-message "which-key: '$k' copied to buffer" 2>/dev/null || true
          ;;
        *)
          # Extract the exact bound command for this key, preserving original
          # spacing/quoting, then run it AFTER this popup closes (via a
          # deferred source-file) so display-popup binds don't nest.
          cmd="$(tmux list-keys -T "$table" | awk -v K="$k" '
            {
              for (i = 1; i <= NF; i++) if ($i == "-T") { ti = i; break }
              key = $(ti + 2); gsub(/^"|"$/, "", key)
              if (key != K) next
              n = ti + 2; pos = 1
              for (i = 1; i <= n; i++) {
                pos = index(substr($0, pos), $i) + pos - 1 + length($i)
              }
              c = substr($0, pos); sub(/^[ \t]+/, "", c)
              print c; exit
            }')"
          [ -z "$cmd" ] && exit 0
          tmp="$(mktemp -t which-key.XXXXXX)"
          printf '%s\n' "$cmd" > "$tmp"
          tmux run-shell -b "sleep 0.15; tmux source-file '$tmp'; rm -f '$tmp'" \
            2>/dev/null || true
          ;;
      esac
    }
