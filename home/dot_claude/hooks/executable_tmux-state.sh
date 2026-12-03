#!/usr/bin/env bash
# Claude Code hook: mirror the session state into the tmux window list.
# Sets the window options @claude (icon) and @claude_state (name); tmux.conf
# appends #{@claude} to window-status-format and clears "done" on visit.
#
#   working  - Claude is busy (prompt sent, tool running)
#   waiting  - Claude needs you (permission prompt, question)
#   done     - turn finished while you were looking elsewhere
#   error    - turn ended with an API error
# An interrupted turn (Esc) fires no Stop; idle_prompt clears it a minute later.
[[ -n $TMUX && -n $TMUX_PANE ]] || exit 0
input=$(cat)
event=$(jq -r '.hook_event_name // empty' <<<"$input")
tool=$(jq -r '.tool_name // empty' <<<"$input")

case $event in
    UserPromptSubmit | PostToolUse | PostToolUseFailure) state=working ;;
    PreToolUse)
        # Questions block on the user just like permission prompts do.
        [[ $tool == AskUserQuestion ]] && state=waiting || state=working ;;
    PermissionRequest) state=waiting ;;
    Notification)
        if [[ $(jq -r '.notification_type // empty' <<<"$input") == idle_prompt ]]; then
            # Idle for about a minute. Stop does not fire when a turn is
            # interrupted (Esc), so a working/waiting marker is stale here.
            current=$(tmux display -p -t "$TMUX_PANE" '#{@claude_state}' 2>/dev/null)
            [[ $current == working || $current == waiting ]] || exit 0
            state=clear
        else
            state=waiting
        fi ;;
    Stop) state='done' ;;
    StopFailure) state=error ;;
    SessionStart | SessionEnd) state=clear ;;
    *) exit 0 ;;
esac

# A finished turn in the window you are looking at needs no marker.
if [[ $state == 'done' ]]; then
    seen=$(tmux display -p -t "$TMUX_PANE" '#{&&:#{window_active},#{session_attached}}' 2>/dev/null)
    [[ $seen == 1 ]] && state=clear
fi

case $state in
    working) icon=$'\uf013' ;;   # nf-fa-cog
    waiting) icon=$'\uf0f3' ;;   # nf-fa-bell
    done) icon=$'\uf00c' ;;      # nf-fa-check
    error) icon=$'\uf00d' ;;     # nf-fa-times
esac

if [[ $state == clear ]]; then
    tmux set -w -t "$TMUX_PANE" -u @claude \; set -w -t "$TMUX_PANE" -u @claude_state
else
    tmux set -w -t "$TMUX_PANE" @claude "$icon" \; set -w -t "$TMUX_PANE" @claude_state "$state"
fi 2>/dev/null
exit 0
