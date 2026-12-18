pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

// Local addition: the default output's volume, event-driven (no polling).
Singleton {
    id: root
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property bool ready: sink !== null && sink.audio !== null
    readonly property real volume: ready ? sink.audio.volume : 0
    readonly property bool muted: ready ? sink.audio.muted : false
    readonly property int percent: Math.round(volume * 100)
    readonly property real maxVolume: 1.5

    // Material Symbols: volume_off / volume_mute / volume_down / volume_up
    readonly property string icon: muted ? "" : (percent === 0 ? "" : (percent < 50 ? "" : ""))

    PwObjectTracker {
        objects: [root.sink]
    }

    function change(delta) {
        if (ready)
            sink.audio.volume = Math.max(0, Math.min(maxVolume, sink.audio.volume + delta));
    }
    function toggleMute() {
        if (ready)
            sink.audio.muted = !sink.audio.muted;
    }
}
