# tmux-which-key

A which-key style popup for tmux. Replaces the default `prefix + ?` key list
with a searchable [fzf](https://github.com/junegunn/fzf) popup that merges
built-in, custom and plugin key bindings. Each bind shows its `-N`
description if it has one, otherwise a trimmed command string.

```
·  = bind has a description (built-in or your own `bind -N "..."`)
»  = raw command (plugin binds / binds without a note)
```

`ENTER` runs the selected binding (the popup closes first, so `display-popup`
binds like lazygit work fine). `ESC` closes the popup. Type to fuzzy-search.

## Requirements

- tmux 3.1+ (uses `list-keys -N`)
- `fzf`
- `bash` (POSIX-ish; works with the macOS system bash 3.2)

## Install (tpm)

Add to `~/.tmux.conf`:

```tmux
set -g @plugin 'kaiiserni/tmux-which-key'
```

Then press `prefix + I` to fetch it.

### Manual install

```sh
git clone https://github.com/kaiiserni/tmux-which-key ~/.tmux/plugins/tmux-which-key
run-shell ~/.tmux/plugins/tmux-which-key/tmux-which-key.tmux
```

## Options

| Option | Default | Description |
| --- | --- | --- |
| `@which-key-key` | `?` | Prefix key(s) that open the popup. Space-separated for multiple, e.g. `'? Space'` |
| `@which-key-width` | `80%` | Popup width |
| `@which-key-height` | `80%` | Popup height |
| `@which-key-table` | `prefix` | Key table to list (`prefix`, `root`, `copy-mode-vi`, etc.) |
| `@which-key-enter-action` | `exec` | `exec` = run the selected binding; `buffer` = copy the key to the tmux buffer; `send` = send the key to the active pane |

Example:

```tmux
set -g @which-key-key '?'
set -g @which-key-width '70%'
set -g @which-key-enter-action 'buffer'
```

## Make your own binds show up nicely

Add a `-N` note to your custom binds so they render as `·` with a readable
description instead of the raw command:

```tmux
bind -N "Lazygit (popup)" g display-popup -E -w 90% -h 80% lazygit
```

## License

MIT
