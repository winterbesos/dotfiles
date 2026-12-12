#!/usr/bin/env bash
# Status belongs to the session, borders and zoom to the original window.
set -eu
session=$1
window=$2
saved=$(tmux show-options -qv -t "$session" @focus_saved)
if [[ -n $saved ]]; then
    read -r window status border zoom <<< "$saved"
    if [[ $status == inherit ]]; then
        tmux set-option -u -t "$session" status
    else
        tmux set-option -t "$session" status "$status"
    fi
    tmux set-option -u -t "$session" @focus_saved
    current=$(tmux display-message -p -t "$window" '#{window_id} #{window_zoomed_flag}')
    [[ $current == "$window "* ]] || exit 0
    if [[ $border == inherit ]]; then
        tmux set-window-option -u -t "$window" pane-border-status
    else
        tmux set-window-option -t "$window" pane-border-status "$border"
    fi
    if [[ ${current##* } != "$zoom" ]]; then
        tmux resize-pane -Z -t "$window"
    fi
else
    status=$(tmux show-options -qv -t "$session" status)
    border=$(tmux show-options -wqv -t "$window" pane-border-status)
    zoom=$(tmux display-message -p -t "$window" '#{window_zoomed_flag}')
    tmux set-option -t "$session" @focus_saved "$window ${status:-inherit} ${border:-inherit} $zoom"
    tmux set-option -t "$session" status off
    tmux set-window-option -t "$window" pane-border-status off
    if [[ $zoom == 0 ]]; then
        tmux resize-pane -Z -t "$window"
    fi
fi
