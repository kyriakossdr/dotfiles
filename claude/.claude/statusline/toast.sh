#!/usr/bin/env bash
# Desktop toasts for Claude Code (replaces herdr's built-in toasts, which can't be customised).
#   toast.sh done       — Stop hook: Claude finished a response
#   toast.sh approval   — Notification hook: Claude waits for a permission decision
# The hook returns at once; a detached worker waits DELAY seconds, then sends the toast only if
#   - the session still needs you (approval not answered yet / no new turn started), and
#   - you are NOT already looking at it (its herdr pane focused AND the terminal window active).
DELAY=3
here="$(dirname "$(readlink -f "$0")")"

# ---------------------------------------------------------------- hook entry
if [ "$1" != "--deliver" ]; then
  kind="$1"
  input=$(cat)
  if [ "$kind" = approval ]; then
    type=$(jq -r '.notification_type // empty' <<<"$input")
    if [ -n "$type" ]; then
      [ "$type" = permission_prompt ] || exit 0
    else
      grep -qi 'permission\|approv' <<<"$(jq -r '.message // empty' <<<"$input")" || exit 0
    fi
  fi
  tmp=$(mktemp "${TMPDIR:-/tmp}/claude-toast.XXXXXX")
  printf '%s' "$input" > "$tmp"
  setsid -f bash "$0" --deliver "$kind" "$tmp" >/dev/null 2>&1 </dev/null
  exit 0
fi

# ---------------------------------------------------------------- detached worker
kind="$2"; tmp="$3"
input=$(cat "$tmp"); rm -f "$tmp"
sleep "$DELAY"

j() { jq -r "$1 // empty" <<<"$input"; }
cwd=$(j '.cwd'); transcript=$(j '.transcript_path'); session=$(j '.session_id')
where="${cwd##*/}"

# herdr: pane state, focus and labels
looking_pane=""
if [ -n "$HERDR_PANE_ID" ] && command -v herdr >/dev/null; then
  snap=$(herdr api snapshot 2>/dev/null | jq -c '.result.snapshot' 2>/dev/null)
  if [ -n "$snap" ] && [ "$snap" != null ]; then
    read -r status focused ws_label tab_label tabs_in_ws < <(jq -r --arg p "$HERDR_PANE_ID" '
      (.panes[] | select(.pane_id == $p)) as $pane
      | (.workspaces[] | select(.workspace_id == $pane.workspace_id)) as $ws
      | (.tabs[] | select(.tab_id == $pane.tab_id)) as $tab
      | [ $pane.agent_status, (.focused_pane_id == $p),
          ($ws.label | gsub(" "; "_")), ($tab.label | gsub(" "; "_")), $ws.tab_count ] | @tsv' <<<"$snap")
    # Still relevant?
    [ "$kind" = approval ] && [ -n "$status" ] && [ "$status" != blocked ] && exit 0
    [ "$kind" = done ] && [ "$status" = working ] && exit 0
    [ "$focused" = true ] && looking_pane=1
    [ -n "$ws_label" ] && where="$ws_label"
    [ "${tabs_in_ws:-1}" -gt 1 ] 2>/dev/null && [ -n "$tab_label" ] && where+=" › $tab_label"
  fi
else
  looking_pane=1   # not in herdr: only the window check below decides
fi

# Hyprland: is the active window the terminal that shows this session?
window_active=""
if command -v hyprctl >/dev/null; then
  active_pid=$(hyprctl activewindow -j 2>/dev/null | jq -r '.pid // empty')
  if [ -n "$active_pid" ]; then
    is_under_active() {   # does process $1 descend from the active window's process?
      local p=$1
      while [ -n "$p" ] && [ "$p" -gt 1 ]; do
        [ "$p" = "$active_pid" ] && return 0
        p=$(ps -o ppid= -p "$p" 2>/dev/null | tr -d ' ')
      done
      return 1
    }
    if [ -n "$HERDR_PANE_ID" ]; then
      # herdr's server may not run under the terminal, so check the attached herdr clients
      for c in $(pgrep -x herdr); do is_under_active "$c" && { window_active=1; break; }; done
    else
      is_under_active "$PPID" && window_active=1
    fi
  fi
fi
[ -n "$looking_pane" ] && [ -n "$window_active" ] && exit 0

# ---------------------------------------------------------------- content
# one line, no markdown, cut to $1 chars, escaped for the notification markup
clean() { tr '\n\t' '  ' | sed -E 's/[`*#]+//g; s/ +/ /g; s/^ //' | cut -c1-"$1" \
          | sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g'; }

if [ "$kind" = done ]; then
  title="Claude Code · έτοιμο · $where"
  text=$(j '.last_assistant_message')
  if [ -z "$text" ] && [ -f "$transcript" ]; then
    text=$(jq -r 'select(.type=="assistant" and (.isSidechain|not))
                  | .message.content[]? | select(.type=="text") | .text' "$transcript" 2>/dev/null | tail -n 40)
  fi
  snippet=$(clean 140 <<<"$text")
  stats=""
  if [ -f "$transcript" ]; then
    read -r start in cached out < <(jq -n -r -f "$here/turn.jq" "$transcript" 2>/dev/null \
      | jq -r '[.start // "", .uncached_h, .cache_read_h, .out_h] | @tsv')
    if [ -n "$start" ]; then
      secs=$(( $(date +%s) - DELAY - $(date -d "$start" +%s) ))
      if [ "$secs" -ge 60 ]; then dur="$((secs / 60))m $((secs % 60))s"; else dur="${secs}s"; fi
      stats="$dur · "
    fi
    [ -n "$out" ] && stats+="in $in · cached $cached · out $out"
  fi
  # stats line: normal size (small text distorts the font), dimmed gray like the rest of the setup
  body="$snippet"; [ -n "$stats" ] && body+=$'\n'"<span foreground=\"#8a8a8a\">$stats</span>"
else
  title="Claude Code · θέλει έγκριση · $where"
  detail=""
  if [ -f "$transcript" ]; then
    # last tool call of the main thread (one line, even for multi-line commands)
    detail=$(jq -n -r '[inputs | select(.type=="assistant" and (.isSidechain|not))
      | .message.content[]? | select(.type=="tool_use")] | last // empty
      | "\(.name): \(.input.command // .input.file_path // .input.url // .input.description // .input.pattern // "")"
      | gsub("\n"; " ")' "$transcript" 2>/dev/null)
  fi
  body=$(clean 200 <<<"${detail:-$(j '.message')}")
fi

notify-send \
  --app-name="Claude Code" \
  --icon="$here/icons/claude-color.png" \
  --urgency=normal \
  -h "string:x-canonical-private-synchronous:claude-${session:-x}" \
  "$title" "$body" 2>/dev/null
exit 0
