#!/usr/bin/env bash
# Remove omarchy-ultrawide: drop its lines from hyprland.lua and delete its two files.
set -euo pipefail

hypr="${XDG_CONFIG_HOME:-$HOME/.config}/hypr"
main="$hypr/hyprland.lua"
begin="-- >>> omarchy-ultrawide >>>"
end="-- <<< omarchy-ultrawide <<<"

if [[ -f "$main" ]] && grep -qF -- "$begin" "$main"; then
  cp "$main" "$main.bak.$(date +%s)"
  awk -v b="$begin" -v e="$end" '$0==b{skip=1} !skip{print} $0==e{skip=0}' "$main" > "$main.tmp"
  # Drop the blank line install.sh put before the block.
  sed -i -e :a -e '/^\n*$/{$d;N;ba' -e '}' "$main.tmp"
  mv "$main.tmp" "$main"
  echo "Removed omarchy-ultrawide from hyprland.lua (backup saved next to it)."
fi

rm -f "$hypr/ultrawide.lua" "$hypr/ultrawide-center.lua"
echo "Deleted ultrawide.lua and ultrawide-center.lua."

if command -v hyprctl >/dev/null && hyprctl version >/dev/null 2>&1; then
  hyprctl reload >/dev/null
  echo "Reloaded Hyprland. Omarchy's defaults are back."
fi
