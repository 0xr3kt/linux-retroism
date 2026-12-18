import Quickshell
import Quickshell.Wayland
import QtQuick

import ".."
import "../popups" as Popups

/* Local addition: on-screen display for volume and screen brightness. Appears when either
 * changes (from the keys, the bar, or any app) and hides itself after a moment. While hidden the
 * window does not exist, so it costs nothing. */
Scope {
    id: osd
    property bool armed: false // ignore the values that arrive while the shell starts
    property bool showing: false
    property string kind: "volume" // or "brightness"
    readonly property bool bright: kind === "brightness"
    readonly property string title: bright ? "Brightness" : (Audio.muted ? "Muted" : "Volume")
    readonly property string icon: bright ? Brightness.icon : Audio.icon
    readonly property int percent: bright ? Brightness.percent : Audio.percent
    readonly property string label: !bright && Audio.muted ? "off" : percent + "%"
    readonly property int blockCount: bright ? 10 : 15

    Timer {
        interval: 1500
        running: true
        onTriggered: osd.armed = true
    }
    Timer {
        id: hideTimer
        interval: 1400
        onTriggered: osd.showing = false
    }
    Connections {
        target: Audio
        function onVolumeChanged() {
            if (Audio.ready)
                osd.poke("volume");
        }
        function onMutedChanged() {
            if (Audio.ready)
                osd.poke("volume");
        }
    }
    Connections {
        target: Brightness
        function onPercentChanged() {
            if (Brightness.ready)
                osd.poke("brightness");
        }
    }
    function poke(what) {
        if (!armed)
            return;
        kind = what;
        showing = true;
        hideTimer.restart();
    }

    LazyLoader {
        active: osd.showing
        PanelWindow {
            color: "transparent"
            implicitWidth: 380
            implicitHeight: 96
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "retroism-osd"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            mask: Region {}
            anchors.bottom: true
            margins.bottom: 90

            // hard drop shadow
            Rectangle {
                x: 4; y: 4
                width: parent.width - 4; height: parent.height - 4
                color: Config.colors.outline
                opacity: 0.6
            }
            Item {
                width: parent.width - 4
                height: parent.height - 4
                Popups.PopupWindowFrame {
                    id: frame
                    windowTitle: osd.title
                    windowTitleIcon: osd.icon
                    windowTitleDecorationWidth: osd.bright ? 108 : 122
                    border.width: 1
                    border.color: Config.colors.outline

                    Row {
                        x: 14
                        y: 38
                        spacing: 10
                        // chunky blocks of 10%. Volume has 15: the last five are the boost range above 100%
                        Rectangle {
                            width: blocks.width + 8
                            height: 34
                            color: Config.colors.highlight
                            border.width: 1
                            border.color: Config.colors.outline
                            Row {
                                id: blocks
                                x: 4
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 2
                                Repeater {
                                    model: osd.blockCount
                                    Rectangle {
                                        required property int index
                                        readonly property bool filled: (index + 1) * 10 <= osd.percent + 4
                                        width: osd.bright ? 25 : 16
                                        height: 26
                                        color: !filled ? Config.colors.shadow : (!osd.bright && Audio.muted ? Config.colors.outlineGradientFade : (index >= 10 ? Config.colors.urgent : Config.colors.accent))
                                        opacity: filled ? 1 : 0.45
                                        border.width: filled ? 1 : 0
                                        border.color: Config.colors.outline
                                    }
                                }
                            }
                        }
                        Text {
                            width: 56
                            height: 34
                            horizontalAlignment: Text.AlignRight
                            verticalAlignment: Text.AlignVCenter
                            font.family: fontMonaco.name
                            font.pixelSize: 20
                            text: osd.label
                            color: Config.colors.text
                        }
                    }
                }
            }
        }
    }
}
