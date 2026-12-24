#!/usr/bin/env bash
# Kept at the old path for compatibility. Ensures layout; never resets/kills work.
set -e
pane=${1:-${TMUX_PANE:-}}
[[ -n "$pane" ]] || { echo 'Run inside tmux or pass a pane ID.' >&2; exit 1; }
session=$(tmux display-message -p -t "$pane" '#{session_id}')
cwd=$(tmux display-message -p -t "$pane" '#{pane_current_path}')
for name in code ai serve; do
    if tmux list-windows -t "$session" -F '#{window_name}' | grep -qx "$name"; then continue; fi
    case "$name" in
        code) tmux new-window -d -t "$session:" -n code -c "$cwd" nvim .;;
        ai) tmux new-window -d -t "$session:" -n ai -c "$cwd" pi;;
        serve) tmux new-window -d -t "$session:" -n serve -c "$cwd";;
    esac
done
