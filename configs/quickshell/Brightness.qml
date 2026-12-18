pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Local addition: screen backlight level. No polling: the kernel file is watched and
// re-read only when something writes to it (brightness keys, the bar, any tool).
Singleton {
    id: root
    readonly property string device: "/sys/class/backlight/intel_backlight"
    property int raw: 0
    property int max: 1
    readonly property bool ready: max > 1
    readonly property int percent: Math.round(raw * 100 / max)
    // Material Symbols: brightness_5 / brightness_6 / brightness_7
    readonly property string icon: percent < 34 ? "" : (percent < 67 ? "" : "")

    FileView {
        path: root.device + "/max_brightness"
        onLoaded: root.max = parseInt(text()) || 1
    }
    FileView {
        id: level
        path: root.device + "/brightness"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.raw = parseInt(text()) || 0
    }

    function change(deltaPercent) {
        const target = Math.max(1, Math.min(100, percent + deltaPercent));
        Quickshell.execDetached(["brightnessctl", "-q", "s", target + "%"]);
    }
    // for keybinds that want to be sure the display updates
    function refresh() {
        level.reload();
    }
}
