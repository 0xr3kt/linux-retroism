#!/bin/bash
# Wallpaper for the Linux Retroism rice. Change WALL to any image;
# the rice's own ones are in ~/Pictures/Wallpapers/retroism/.
WALL="$HOME/Pictures/Wallpapers/retroism/metropolis.png"
pkill -x swaybg 2>/dev/null
exec swaybg -i "$WALL" -m fill
