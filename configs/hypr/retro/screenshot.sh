#!/bin/bash
# Region screenshot to clipboard, with the selection overlay tinted in the
# colours of the active Linux Retroism theme (read from the shell's settings.json).
pidof slurp >/dev/null && exit 0

theme=$(jq -r '.settings.currentTheme // "default"' "$HOME/.config/quickshell/retroism/settings.json" 2>/dev/null)
case "$theme" in
    yorha)  base=d9caba accent=626335 outline=3d3d39 ;;
    cherry) base=f4c9ef accent=c950bb outline=20091d ;;
    indigo) base=bac4e6 accent=3e7c99 outline=1a2135 ;;
    gleep)  base=bae6c5 accent=3e9949 outline=21351a ;;
    *)      base=d8d8d8 accent=207874 outline=000000 ;;
esac

# -b: tint over the whole screen, -s: fill of the selected box, -c: its border
geom=$(slurp -d -b "#${base}66" -s "#${accent}33" -c "#${outline}ff" -w 1 -F monospace) || exit 0
sleep 0.1 # let the overlay disappear before capturing
grim -g "$geom" - | wl-copy --type image/png
