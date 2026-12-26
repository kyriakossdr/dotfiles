#!/usr/bin/env bash
# Claude Code status line — monochrome, matches the Hyprland/waybar palette.
# Shows: model · dir (branch) · ctx % · turn tokens (in/cached/out) · 5h + 7d limits % + reset
input=$(cat)
dir_here="$(dirname "$(readlink -f "$0")")"

j() { jq -r "$1 // empty" <<<"$input"; }

model=$(j '.model.display_name')
cwd=$(j '.workspace.current_dir'); [ -z "$cwd" ] && cwd=$(j '.cwd')
ctx=$(j '.context_window.used_percentage')
transcript=$(j '.transcript_path')

# 256-colour grays: bright text, normal, dim separators
B=$'\e[38;5;253m'; N=$'\e[38;5;248m'; D=$'\e[38;5;240m'; R=$'\e[0m'
sep=" ${D}·${R} "

out="${B}${model}${R}${sep}${N}${cwd##*/}${R}"

branch=$(git -C "$cwd" branch --show-current 2>/dev/null)
if [ -z "$branch" ] && git -C "$cwd" rev-parse --git-dir >/dev/null 2>&1; then
  branch=$(git -C "$cwd" rev-parse --short HEAD 2>/dev/null)   # detached HEAD
fi
[ -n "$branch" ] && out+=" ${D}(${R}${B}${branch}${R}${D})${R}"

[ -n "$ctx" ] && out+="${sep}${N}ctx $(printf '%.0f' "$ctx")%${R}"

if [ -n "$transcript" ] && [ -f "$transcript" ]; then
  # in (uncached) = soft blue · cached = muted green · out = soft amber
  CI=$'\e[38;5;110m'; CC=$'\e[38;5;108m'; CO=$'\e[38;5;180m'
  turn=$(jq -n -r -f "$dir_here/turn.jq" "$transcript" 2>/dev/null \
         | jq -r 'select(.calls > 0) | "\(.uncached_h) \(.cache_read_h) \(.out_h)"' 2>/dev/null)
  if [ -n "$turn" ]; then
    read -r t_in t_cached t_out <<<"$turn"
    out+="${sep}${D}turn${R} ${CI}in ${t_in}${R} ${CC}cached ${t_cached}${R} ${CO}out ${t_out}${R}"
  fi
fi

# Subscription limits (present after the first response), kept quiet on purpose:
# both limits share one dim segment; a limit only turns amber (>=50%) / red (>=80%),
# and its reset time only appears once it reaches 80%, when it actually matters.
# limit_seg <label> <rate_limits key> <date format for the reset time> [hide below %]
limits=""
limit_seg() {
  local used pct C seg reset at
  used=$(j ".rate_limits.$2.used_percentage")
  [ -z "$used" ] && return
  pct=$(printf '%.0f' "$used")
  [ "$pct" -lt "${4:-0}" ] && return
  if   [ "$pct" -ge 80 ]; then C=$'\e[38;5;167m'
  elif [ "$pct" -ge 50 ]; then C=$'\e[38;5;180m'
  else C="$D"; fi
  seg="${C}$1 ${pct}%${R}"
  reset=$(j ".rate_limits.$2.resets_at")
  if [ "$pct" -ge 80 ] && [ -n "$reset" ]; then
    # resets_at may be epoch seconds/ms or an ISO time
    if [[ "$reset" =~ ^[0-9]+$ ]]; then
      [ ${#reset} -gt 11 ] && reset=$((reset / 1000))
      at=$(date -d "@$reset" +"$3" 2>/dev/null)
    else
      at=$(date -d "$reset" +"$3" 2>/dev/null)
    fi
    [ -n "$at" ] && seg+=" ${D}↻${at}${R}"
  fi
  limits+="${limits:+ }${seg}"
}
limit_seg 5h five_hour '%H:%M'
limit_seg 7d seven_day '%a %H:%M' 50   # weekly fills slowly: hidden until 50%
[ -n "$limits" ] && out+="${sep}${limits}"

printf '%s' "$out"
