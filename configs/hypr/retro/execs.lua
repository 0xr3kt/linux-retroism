-- Linux Retroism autostart. Replaces hyprland/execs.lua while the rice is active
-- (same services as before; the ii shell swapped for the retro bar + helpers).
hl.on("hyprland.start", function ()

    hl.exec_cmd("$HOME/.config/hypr/hyprland/scripts/start_geoclue_agent.sh")

    -- The ii shell was also the password-prompt agent, notification daemon and wallpaper
    hl.exec_cmd("/usr/lib/polkit-kde-authentication-agent-1")
    hl.exec_cmd("mako")
    hl.exec_cmd("$HOME/.config/hypr/retro/wallpaper.sh")

    -- Bar, start menu, launcher
    hl.exec_cmd("qs -c retroism")

    -- SDDM autologin + lock at startup = one password prompt (same as before)
    hl.exec_cmd("hyprlock -c " .. os.getenv("HOME") .. "/.config/hypr/retro/hyprlock.conf")

    -- Core components
    hl.exec_cmd("gnome-keyring-daemon --start --components=secrets")
    hl.exec_cmd("hypridle -c " .. os.getenv("HOME") .. "/.config/hypr/retro/hypridle.conf")
    hl.exec_cmd("dbus-update-activation-environment --all")
    hl.exec_cmd("sleep 1 && dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")

    -- Audio
    hl.exec_cmd("easyeffects --hide-window --service-mode")

    -- Clipboard history
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")

    -- Cursor
    hl.exec_cmd("hyprctl setcursor Bibata-Modern-Classic 24")
end)
