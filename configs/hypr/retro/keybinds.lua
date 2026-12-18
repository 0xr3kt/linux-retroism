-- Linux Retroism keybind layer.
--
-- All existing shortcuts (hyprland/keybinds.lua + custom/keybinds.lua) stay
-- loaded as they are. The retro shell is only a bar + start menu + launcher,
-- so this file just re-points the launcher and neutralises the few binds that
-- would otherwise start or modify the ii shell.

local function rebind(keys, dispatcher, opts)
    hl.unbind(keys)
    hl.bind(keys, dispatcher, opts or {})
end

-- Super tap / Super+D-style launcher: the retro app launcher on the focused monitor
-- (falls back to fuzzel if the shell is down)
local launcher = hl.dsp.exec_cmd(
    "qs -c retroism ipc call appLauncher_$(hyprctl monitors -j | jq -r '.[] | select(.focused) | .name') toggleAppLauncher"
    .. " || pkill fuzzel || fuzzel")
rebind("SUPER + SUPER_L", launcher, { release = true, description = "Shell: App launcher" })
rebind("SUPER + SUPER_R", launcher, { release = true })

-- Restart the shell
rebind("CTRL + SUPER + R", hl.dsp.exec_cmd("pkill -f '^qs -c retroism'; qs -c retroism"),
    { description = "Shell: Restart bar" })

-- Wallpaper: the ii wallpaper picker would rewrite ii's colours; open the wallpaper script instead
rebind("CTRL + SUPER + T", hl.dsp.exec_cmd("xdg-open ~/.config/hypr/retro/wallpaper.sh"),
    { description = "Shell: Edit wallpaper script" })

-- Shell config
rebind("CTRL + SUPER + Slash", hl.dsp.exec_cmd("xdg-open ~/.config/quickshell/retroism/settings.json"),
    { description = "Edit shell config" })
hl.unbind("SHIFT + SUPER + ALT + Slash") -- ii welcome window

-- Brightness keys: same step as before, without the ii round-trip
rebind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl s 5%+"), { locked = true, repeating = true })
rebind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl s 5%-"), { locked = true, repeating = true })

-- Screenshot: region to clipboard, selection overlay in the active theme's colours.
-- (Not hyprshot: it hardcodes slurp's white tint, and its --freeze overlay could cover the selection.)
rebind("SUPER + SHIFT + S", hl.dsp.exec_cmd("$HOME/.config/hypr/retro/screenshot.sh"),
    { description = "Utilities: Screen snip" })

-- Escape hatch
hl.bind("CTRL + SUPER + ALT + BackSpace", hl.dsp.exec_cmd("$HOME/.local/bin/rice ii"),
    { description = "Switch back to the illogical-impulse rice" })

-- Clipboard history: the retro shell's own window (shows picture previews).
rebind("SUPER + V", hl.dsp.exec_cmd("pkill fuzzel; qs -c retroism ipc call clipboard toggle"),
    { description = "Retro: Clipboard history" })

-- Power menu: the retro shell's "Shut Down" dialog
rebind("CTRL + ALT + Delete", hl.dsp.exec_cmd("pkill wlogout; qs -c retroism ipc call power toggle"),
    { description = "Retro: Shut Down dialog" })
