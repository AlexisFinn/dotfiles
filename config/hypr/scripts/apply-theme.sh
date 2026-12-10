#!/bin/bash
# Applies the current wpg/wal palette and wallpaper to the running Hyprland session.
set -u

hypr_dir=/home/alexis/.config/hypr

if [ -z "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
    echo "apply-theme: not running under Hyprland" >&2
    exit 1
fi

"$hypr_dir/scripts/gen-colors.py" || { echo "apply-theme: gen-colors.py failed" >&2; exit 1; }
# Only the frame on screen is redrawn; hyprland-theme-picker draws another one when it is chosen.
frame=$("$HOME/bin/hyprland-theme-picker" status 2>/dev/null | sed -n 's/^frame: //p')
if [ -n "$frame" ] && [ "$frame" != none ]; then
    "$hypr_dir/scripts/gen-borders.py" "$frame" || echo "apply-theme: gen-borders.py failed" >&2
fi

# hyprland.lua reads the colours at load time. The desk shell follows the palette file by
# itself, wallpaper included.
hyprctl reload >/dev/null
