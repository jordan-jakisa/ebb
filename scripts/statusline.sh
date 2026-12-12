#!/bin/sh
# Claude Code status line command: saves the session JSON (which carries rate_limits) for TicUsage.
dir="$HOME/Library/Application Support/TicUsage"
mkdir -p "$dir"
input=$(cat)
case "$input" in
  *'"rate_limits"'*) printf '%s' "$input" > "$dir/statusline.tmp" && mv "$dir/statusline.tmp" "$dir/statusline.json" ;;
esac
