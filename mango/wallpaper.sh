#!/usr/bin/env bash
# Pick a random wallpaper from ~/Wallpapers and apply it with swaybg.
# Avoids repeating the previous pick when more than one image is available.

WALLPAPER_DIR="${WALLPAPER_DIR:-$HOME/Wallpapers}"
STATE="${XDG_RUNTIME_DIR:-/tmp}/current-wallpaper"

# -L follows symlinks: ~/Wallpapers is itself a symlink into the dotfiles repo.
mapfile -t imgs < <(find -L "$WALLPAPER_DIR" -type f \
    \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \))
[ "${#imgs[@]}" -eq 0 ] && exit 0

last=""
[ -f "$STATE" ] && last="$(cat "$STATE")"

# Prefer an image different from the last one; fall back if that leaves nothing.
img="$(printf '%s\n' "${imgs[@]}" | grep -vxF -- "$last" | shuf -n1)"
[ -z "$img" ] && img="$(printf '%s\n' "${imgs[@]}" | shuf -n1)"

printf '%s' "$img" > "$STATE"

# NixOS wraps the binary (comm is ".swaybg-wrapped"), so match on the command
# line rather than an exact process name.
pkill -f 'swaybg -i' 2>/dev/null
swaybg -i "$img" -m fill >/dev/null 2>&1 &
disown
