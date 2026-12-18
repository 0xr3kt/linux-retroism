import Quickshell
import Quickshell.Wayland
import QtQuick

import ".."
import "../popups" as Popups

/* Local addition: on-screen volume display. Appears when the volume or mute state changes
 * (from the keys, the bar, or any app) and hides itself after a moment. While hidden the
 * window does not exist, so it costs nothing. */
Scope {
    id: osd
    property bool armed: false // ignore the values that arrive while the shell starts
    property bool showing: false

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
            osd.poke();
        }
        function onMutedChanged() {
            osd.poke();
        }
    }
    function poke() {
        if (!armed || !Audio.ready)
            return;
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
                    windowTitle: Audio.muted ? "Muted" : "Volume"
                    windowTitleIcon: Audio.icon
                    windowTitleDecorationWidth: 122
                    border.width: 1
                    border.color: Config.colors.outline

                    Row {
                        x: 14
                        y: 38
                        spacing: 10
                        // 15 chunky blocks of 10%: the last five are the boost range above 100%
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
                                    model: 15
                                    Rectangle {
                                        required property int index
                                        readonly property bool filled: (index + 1) * 10 <= Audio.percent + 4
                                        width: 16
                                        height: 26
                                        color: !filled ? Config.colors.shadow : (Audio.muted ? Config.colors.outlineGradientFade : (index >= 10 ? Config.colors.urgent : Config.colors.accent))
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
                            text: Audio.muted ? "off" : Audio.percent + "%"
                            color: Config.colors.text
                        }
                    }
                }
            }
        }
    }
}
