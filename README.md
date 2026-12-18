<div align="center">

# <img src="https://media3.giphy.com/media/l4FGr7tMjH3ajuwy4/giphy.gif" width="4%"> Linux Retroism <img src="https://media3.giphy.com/media/l4FGr7tMjH3ajuwy4/giphy.gif" width="4%">

</div>

<div align="center">

<a href="https://discord.gg/gleep">![badge](https://img.shields.io/badge/discord-262622?style=for-the-badge&logo=discord&logoColor=262622&logoSize=auto&color=e2e2d3) </a>
<a href="https://ko-fi.com/diinki">![badge](https://img.shields.io/badge/tip-262622?style=for-the-badge&logo=kofi&logoColor=262622&logoSize=auto&color=e2e2d3) </a>
<a href="https://youtube.com/@diinkikot">![badge](https://img.shields.io/badge/youtube_video-262622?style=for-the-badge&logo=youtube&logoColor=262622&logoSize=auto&color=e2e2d3) </a>

</div>

<div align="center">

▐ **Linux Retroism is a Linux-rice based on the 1980-1990's user-interface aesthetic** ▌

</div>

## About this fork

Personal fork of [diinki/linux-retroism](https://github.com/diinki/linux-retroism) (MIT). Upstream is an early
release; this fork ports it to **Hyprland 0.57+** (Lua config), fixes what was broken, and fills in the parts of a
desktop that were missing: volume and brightness, clipboard, power menu, lock screen, and matching themes for the
file manager and browser. Everything is built to stay light: no polling, no blur, no animations, and windows that
do not exist while they are closed.

![Desktop](screenshots/fork/desktop.jpg)

| | |
|:---:|:---:|
| ![Start menu](screenshots/fork/startmenu.png) | ![Shut Down dialog](screenshots/fork/power.png) |
| **Start menu** — system details, files, terminal, settings, power | **Shut Down** — dithered dim, and a little computer that reacts to your choice |
| ![Lock screen](screenshots/fork/lock.jpg) | ![Volume display](screenshots/fork/volume.png) |
| **Lock / login** — hyprlock in the same style | **Volume and brightness** — on-screen display and bar indicators |

### What this fork adds

**Shell (quickshell)**

| Feature | Where | Notes |
|---|---|---|
| Volume indicator + on-screen display | `Audio.qml`, `taskbar/VolumeWidget.qml`, `widgets/VolumeOsd.qml` | PipeWire events; scroll to change, click to mute, right-click for the mixer |
| Brightness indicator + on-screen display | `Brightness.qml`, `taskbar/BrightnessWidget.qml` | watches the backlight file; scroll to change |
| Clipboard history with picture previews | `widgets/Clipboard.qml` | `cliphist`; type to filter, Enter copies, Delete removes |
| Shut Down dialog | `widgets/PowerMenu.qml` | lock, sleep, hibernate, log out, restart, shut down; letter shortcuts |
| Music deck | `widgets/MusicDeck.qml` | draggable desktop widget for any MPRIS player; toggle from the bar |
| App launcher fixes | `popups/AppLauncher.qml` | Enter launches the top match, arrow keys, full list on first open |
| Menus as layer surfaces | `popups/StartMenu.qml`, `popups/ThemeMenu.qml` | screenshots can now select over an open menu |
| Start menu fixes | `popups/StartMenu.qml` | files/terminal buttons launch again, power button, user and host |

**Hyprland (`configs/hypr/retro/`)**

- `look.lua`, `execs.lua`, `keybinds.lua` — Lua port of the look, autostart and a keybind layer that keeps
  [end-4 illogical-impulse](https://github.com/end-4/dots-hyprland) shortcuts, so both rices can share one config.
- `hyprlock.conf` + `hypridle.conf` — the lock screen above, and idle handling that locks with it.
- `screenshot.sh` — region screenshot to the clipboard with the selection tinted in the active theme's colours.

**Apps**

- `configs/kitty` — `yorha` reduced to three colours (beige, near-black, olive), opaque, DejaVu Sans Mono.
- `configs/fish/conf.d/retro_prompt.fish` — plain `[user@host dir]$` prompt, active only in this rice's terminals.
- `configs/kde/RetroismYorha.colors` — KDE colour scheme; with `widgetStyle=Windows`, Dolphin and other Qt apps get
  the classic bevelled look. The icon theme now inherits `breeze` so Qt apps find missing icons.
- `configs/zen/` — Zen Browser theme: square, ruled, beige (`userChrome.css`, `userContent.css`, `user.js`).
- `configs/mako/` — notifications in the same colours.

**Tools**

- `scripts/rice` — `rice retro` / `rice ii` switches between this rice and illogical-impulse, with a snapshot and an
  automatic revert if the config or shell fails to load.

### Shortcuts

| Keys | Action |
|---|---|
| `Super` (tap) | App launcher |
| `Super + V` | Clipboard history |
| `Super + Shift + S` | Region screenshot to clipboard |
| `Super + L` | Lock |
| `Ctrl + Alt + Delete` | Shut Down dialog |
| `Ctrl + Super + R` | Restart the shell |
| `Ctrl + Super + Alt + Backspace` | Switch back to illogical-impulse |

IPC, for your own bindings: `qs -c retroism ipc call <target> <function>` with `clipboard toggle`, `power toggle`,
`musicDeck toggle`, `musicDeck pin`, `startMenu_<screen> toggleStartMenu`, `appLauncher_<screen> toggleAppLauncher`.

### Installing this fork

Do not use `install.sh` on a machine that already has a quickshell or Hyprland setup: it moves the whole
`~/.config/quickshell`, `~/.config/hypr` and `~/.config/kitty` directories away. Instead:

1. Install the packages: `quickshell` `hyprland` `hyprlock` `hypridle` `swaybg` `mako` `cliphist` `wl-clipboard`
   `grim` `slurp` `jq` `brightnessctl` `playerctl` `ttf-dejavu`.
2. Copy `configs/quickshell` to `~/.config/quickshell/retroism` (it runs as `qs -c retroism`).
3. Copy `configs/hypr/retro` to `~/.config/hypr/retro`, and `configs/mako` to `~/.config/mako`.
4. In your `hyprland.lua`, `require("retro.execs")`, `require("retro.look")` and `require("retro.keybinds")`.
5. Copy `icon_theme/RetroismIcons` to `~/.local/share/icons`, `gtk_theme/ClassicPlatinumStreamlined` to
   `~/.local/share/themes`, `wallpapers/` to `~/Pictures/Wallpapers/retroism`, and the two fonts in
   `configs/quickshell/fonts` (Charcoal, Monaco) to `~/.local/share/fonts`.
6. Optional: the kitty, fish, KDE and Zen files listed above.

`retro/execs.lua` and `retro/keybinds.lua` assume an illogical-impulse base; read them before using them elsewhere.
Paths for the wallpaper and profile picture are set in `retro/wallpaper.sh`, `retro/hyprlock.conf` and
`configs/quickshell/settings.json`.

### Credits

All of the original design, the quickshell shell, icon theme and GTK theme are by
[diinki](https://github.com/diinki/linux-retroism). The upstream README follows.

---

---

![image](./screenshots/default.png)

| wallpaper by 96YOTTEA              | wallpaper: Metropolis             |
| ---------------------------------- | --------------------------------- |
| ![image](./screenshots/cherry.png) | ![image](./screenshots/yorha.png) |
|                                    |                                   |

<br>

### Features (v0.1) 🛈

- Automatic installer (`install.sh` script) with backup support
- Fully quickshell-based front-end (taskbar, app launcher, settings menu, etc)
- Theme support & Built-in theme switcher
- Icon theme & GTK theme

<br>

### Dependencies ✓

You can use either Hyprland or SwayFX/Sway, although I actively use & debug on hyprland. The install script
will let you know if any dependencies are missing.

In general, you must install these or else things may break & not work.

<div style="border-left: 4px solid #c8bfa1ff; padding: 12px 100px 1px 12px; background-color: #0000003e; margin-bottom: 8px">
<strong>Window Manager:</strong><br>

`Hyprland` (preferred) or `SwayFX` (less support) | `hyprpaper` or `swaybg`

</div>

<div style="border-left: 4px solid #c8bfa1ff; padding: 12px 100px 1px 12px; background-color: #0000003e; margin-bottom: 8px">
<strong>Applications:</strong><br>

`nemo`, `kitty`, `nwg-look`, `quickshell`

</div>

<div style="border-left: 4px solid #c8bfa1ff; padding: 12px 4px 1px 12px; background-color: #0000003e; margin-bottom: 8px">
<strong>Utilities:</strong><br>

`grim`, `slurp`, `swappy`, `hyprshot`, `wl-clipboard`, `mako`, `dconf`, `jq`, `socat`,

</div>

<br>

### Download & Installation 🡇

<div style="border-left: 4px solid #c8bfa1ff; padding: 12px 4px 1px 2px; background-color: #0000003e; margin-bottom: 12px">

- After you've installed or cloned the repo, simply run the included `install.sh` script.
- Note that you must still manually move the GTK theme and Icon
  theme to `~/.local/share/icons` and `~/.local/share/themes`
  respectively. You can set them to be active with the nwg-look
  GUI.
- To update, simply get a newer version, and run the `install.sh` script once more.
- You can also manually move the config directories if you wish to manually install.
</div>

I recommend getting versions from the `releases` page, but you can also git clone the repo if you
want the latest changes at a higher risk.

The script will take care of everything and will create a backups of all
existing config files that it would replace.

<br>

### ✦ Notes & TODO Lists

I recommend using Hyprland, as there are some issues sway has with NVIDIA GPUs in my experience.
I will attempt to add fixes to sway if any bugs occur.

Both the Icon theme and GTK theme are very early, I will continue to edit and improve them in
future versions.

**v0.2 TODO List:**

- [ ] Update GTK Theme to be less janky.
- [ ] Higher res icon theme and more icons.
- [ ] Proper settings menu, change font sizes, font, wallpapers, etc.
- [ ] Refactor quickshell code where need be.
- [ ] Better laptop support (battery indicator)
- [ ] UI/UX Improvements

### ✦ License

This project is licensed under the permissive MIT license, which is included in the root directory
of this repository.
