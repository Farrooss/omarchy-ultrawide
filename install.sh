#!/usr/bin/env bash
# Install omarchy-ultrawide into ~/.config/hypr without touching your own files,
# except for two require lines added to the end of hyprland.lua.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
hypr="${XDG_CONFIG_HOME:-$HOME/.config}/hypr"
main="$hypr/hyprland.lua"
begin="-- >>> omarchy-ultrawide >>>"
end="-- <<< omarchy-ultrawide <<<"

if [[ ! -f "$main" ]]; then
  echo "No $main found. This needs Omarchy with Hyprland's Lua config." >&2
  exit 1
fi

install -m 0644 "$here/hypr/ultrawide.lua" "$hypr/ultrawide.lua"
install -m 0644 "$here/hypr/ultrawide-center.lua" "$hypr/ultrawide-center.lua"
echo "Copied ultrawide.lua and ultrawide-center.lua to $hypr"

if grep -qF -- "$begin" "$main"; then
  echo "hyprland.lua already loads omarchy-ultrawide."
else
  cp "$main" "$main.bak.$(date +%s)"
  printf '\n%s\nrequire("hypr.ultrawide")\nrequire("hypr.ultrawide-center")\n%s\n' "$begin" "$end" >> "$main"
  echo "Added omarchy-ultrawide to hyprland.lua (backup saved next to it)."
fi

if command -v hyprctl >/dev/null && hyprctl version >/dev/null 2>&1; then
  hyprctl reload >/dev/null
  errors="$(hyprctl configerrors)"
  if [[ -n "${errors//[[:space:]]/}" ]]; then
    echo "Hyprland reported config errors:" >&2
    echo "$errors" >&2
    echo "Run ./uninstall.sh to undo." >&2
    exit 1
  fi
  echo "Reloaded Hyprland. Done."
fi
