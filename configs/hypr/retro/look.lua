-- Linux Retroism look — Lua port of the repo's configs/hypr/hyprland.conf
-- (the repo ships old .conf syntax, which Hyprland 0.57 no longer reads).
-- Not ported on purpose: its monitor layout, us/se keyboard layout,
-- no_hardware_cursors and un-natural touchpad scrolling.

hl.config({
    general = {
        gaps_in = 5,
        gaps_out = 10,
        border_size = 1,
        col = {
            active_border = "rgb(d9caba)",
            inactive_border = "rgb(baafa1)",
        },
        resize_on_border = true,
    },
    decoration = {
        rounding = 0,
        active_opacity = 1.0,
        inactive_opacity = 1.0,
        dim_inactive = false,
        shadow = {
            enabled = true,
            range = 2,
            render_power = 4,
            sharp = false,
            color = "rgba(000000d9)",
            offset = { 2, 2 },
            scale = 1,
        },
        blur = {
            enabled = false,
        },
    },
    animations = {
        enabled = false,
    },
    dwindle = {
        preserve_split = true,
    },
    misc = {
        background_color = "rgba(101010FF)",
    },
})

-- The rice keeps every window solid: cancel the glassy opacity rules from custom/rules.lua
hl.window_rule({ match = { class = "^(kitty)$" },                     opacity = "1.0 1.0" })
hl.window_rule({ match = { class = "^(firefox)$" },                   opacity = "1.0 1.0" })
hl.window_rule({ match = { class = "^(zen|zen-browser|zen-alpha)$" }, opacity = "1.0 1.0" })

-- The retro shell's settings window
hl.window_rule({ match = { title = "^(RetroismSettingsWindow)$" }, float = true })
