import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import QtQuick

import ".."
import "../popups" as Popups

/* Local addition: "Shut Down" dialog in the style of a classic desktop.
 *   open/close:  qs -c retroism ipc call power toggle   (start menu power button, Ctrl+Alt+Delete)
 *   Up/Down choose · Enter = OK · Esc = Cancel · or press the underlined letter to do it at once
 * The screen behind is dimmed with a 2x2 dither tile. Nothing exists while it is closed. */
Scope {
    id: power
    property bool open: false

    readonly property var actions: [
        { key: "L", name: "Lock the screen", face: "", say: "locked.", cmd: "loginctl lock-session" },
        { key: "U", name: "Sleep", face: "", say: "z z Z", cmd: "systemctl suspend || loginctl suspend" },
        { key: "H", name: "Hibernate", face: "", say: "frozen.", cmd: "systemctl hibernate || loginctl hibernate" },
        { key: "E", name: "Log out", face: "", say: "see you.", cmd: "hyprctl clients -j | jq -r '.[].pid' | xargs kill; pkill Hyprland || loginctl terminate-user $USER" },
        { key: "R", name: "Restart", face: "", say: "again!", cmd: "hyprctl clients -j | jq -r '.[].pid' | xargs kill; systemctl reboot || loginctl reboot" },
        { key: "S", name: "Shut down", face: "", say: "bye.", cmd: "hyprctl clients -j | jq -r '.[].pid' | xargs kill; systemctl poweroff || loginctl poweroff" }
    ]

    IpcHandler {
        target: "power"
        function toggle() {
            power.open = !power.open;
        }
    }
    function run(action) {
        open = false;
        Quickshell.execDetached(["sh", "-c", action.cmd]);
    }

    LazyLoader {
        active: power.open
        PanelWindow {
            id: win
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "retroism-power"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }
            property int selected: 0
            // keys only count half a second after opening, so something typed just as the
            // dialog appears cannot trigger an action
            property bool armed: false
            Timer {
                interval: 500
                running: true
                onTriggered: win.armed = true
            }
            readonly property var current: power.actions[selected]

            // dithered dim, like an old desktop going down
            Image {
                anchors.fill: parent
                source: Qt.resolvedUrl("dither.png")
                fillMode: Image.Tile
                smooth: false
            }
            MouseArea {
                anchors.fill: parent
                onClicked: power.open = false
            }

            Item {
                id: keys
                focus: true
                Component.onCompleted: forceActiveFocus()
                Keys.onEscapePressed: power.open = false
                Keys.onUpPressed: win.selected = (win.selected + power.actions.length - 1) % power.actions.length
                Keys.onDownPressed: win.selected = (win.selected + 1) % power.actions.length
                Keys.onReturnPressed: if (win.armed) power.run(win.current)
                Keys.onEnterPressed: if (win.armed) power.run(win.current)
                Keys.onPressed: event => {
                    if (!win.armed || event.text === "")
                        return;
                    const k = event.text.toUpperCase();
                    for (let i = 0; i < power.actions.length; i++) {
                        if (power.actions[i].key === k) {
                            power.run(power.actions[i]);
                            return;
                        }
                    }
                }
            }

            component PushButton: Item {
                id: pb
                property string label: ""
                property bool isDefault: false
                signal clicked
                width: 96
                height: 30
                Rectangle {
                    // default button gets the classic thick ring
                    visible: pb.isDefault
                    anchors.fill: parent
                    anchors.margins: -4
                    color: "transparent"
                    border.width: 2
                    border.color: Config.colors.outline
                }
                Rectangle { x: 2; y: 2; width: parent.width; height: parent.height; color: Config.colors.outline; visible: !pbArea.pressed }
                Rectangle {
                    x: pbArea.pressed ? 2 : 0
                    y: pbArea.pressed ? 2 : 0
                    width: parent.width
                    height: parent.height
                    color: pbArea.containsMouse ? Config.colors.highlight : Config.colors.base
                    border.width: 1
                    border.color: Config.colors.outline
                    Text {
                        anchors.centerIn: parent
                        font.family: fontCharcoal.name
                        font.pixelSize: 13
                        text: pb.label
                        color: Config.colors.text
                    }
                }
                MouseArea {
                    id: pbArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: pb.clicked()
                }
            }

            Rectangle {
                x: box.x + 6; y: box.y + 6
                width: box.width; height: box.height
                color: Config.colors.outline
                opacity: 0.7
            }
            Item {
                id: box
                width: 580
                height: 344
                anchors.centerIn: parent
                MouseArea { anchors.fill: parent }

                Popups.PopupWindowFrame {
                    windowTitle: "Shut Down"
                    windowTitleIcon: ""
                    windowTitleDecorationWidth: 205
                    border.width: 1
                    border.color: Config.colors.outline

                    /*--- the little computer, reacting to your choice ---*/
                    Item {
                        id: computer
                        x: 26; y: 48
                        width: 190; height: 220
                        // monitor
                        Rectangle { x: 6; y: 6; width: 178; height: 150; color: Config.colors.outline }
                        Rectangle {
                            width: 178; height: 150
                            color: Config.colors.base
                            border.width: 1
                            border.color: Config.colors.outline
                            Rectangle { x: 1; y: 1; width: parent.width - 2; height: 2; color: Config.colors.highlight }
                            Rectangle { x: 1; y: 1; width: 2; height: parent.height - 2; color: Config.colors.highlight }
                            Rectangle {
                                // glass
                                x: 16; y: 14
                                width: 146; height: 104
                                color: Qt.darker(Config.colors.outline, 1.7)
                                border.width: 2
                                border.color: Config.colors.outline
                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    y: 14
                                    font.family: iconFont.name
                                    font.pixelSize: 44
                                    text: win.current.face
                                    color: Qt.lighter(Config.colors.accent, 2.1)
                                }
                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    y: 70
                                    font.family: fontMonaco.name
                                    font.pixelSize: 15
                                    text: win.current.say
                                    color: Qt.lighter(Config.colors.accent, 2.1)
                                }
                            }
                            // floppy slot and lamp
                            Rectangle { x: 96; y: 131; width: 62; height: 4; color: Config.colors.outline }
                            Rectangle { x: 18; y: 130; width: 8; height: 6; color: Config.colors.accent; border.width: 1; border.color: Config.colors.outline }
                        }
                        // neck and foot
                        Rectangle { x: 64; y: 150; width: 50; height: 14; color: Config.colors.shadow; border.width: 1; border.color: Config.colors.outline }
                        Rectangle { x: 30; y: 163; width: 118; height: 14; color: Config.colors.base; border.width: 1; border.color: Config.colors.outline }
                        // keyboard
                        Rectangle { x: 4; y: 190; width: 170; height: 22; color: Config.colors.base; border.width: 1; border.color: Config.colors.outline
                            Grid {
                                x: 6; y: 5
                                columns: 16; rowSpacing: 3; columnSpacing: 3
                                Repeater { model: 32; Rectangle { width: 7; height: 4; color: Config.colors.shadow; border.width: 1; border.color: Config.colors.outline } }
                            }
                        }
                    }

                    /*--- the question and the choices ---*/
                    Text {
                        x: 240; y: 46
                        font.family: fontCharcoal.name
                        font.pixelSize: 15
                        text: "What should the computer do?"
                        color: Config.colors.text
                    }
                    Rectangle {
                        x: 240; y: 74
                        width: 314; height: optionCol.height + 8
                        color: Config.colors.highlight
                        border.width: 1
                        border.color: Config.colors.outline
                        Column {
                            id: optionCol
                            x: 4; y: 4
                            width: parent.width - 8
                            Repeater {
                                model: power.actions
                                Rectangle {
                                    required property var modelData
                                    required property int index
                                    readonly property bool current: index === win.selected
                                    width: optionCol.width
                                    height: 30
                                    color: current ? Config.colors.accent : "transparent"
                                    // radio mark
                                    Rectangle {
                                        x: 8
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: 12; height: 12; radius: 6
                                        color: Config.colors.highlight
                                        border.width: 1
                                        border.color: Config.colors.outline
                                        Rectangle { anchors.centerIn: parent; width: 6; height: 6; radius: 3; color: Config.colors.outline; visible: current }
                                    }
                                    Text {
                                        x: 30
                                        anchors.verticalCenter: parent.verticalCenter
                                        font.family: fontCharcoal.name
                                        font.pixelSize: 14
                                        text: modelData.name
                                        color: current ? Config.colors.highlight : Config.colors.text
                                    }
                                    Text {
                                        anchors.right: parent.right
                                        anchors.rightMargin: 10
                                        anchors.verticalCenter: parent.verticalCenter
                                        font.family: fontMonaco.name
                                        font.pixelSize: 12
                                        text: modelData.key
                                        color: current ? Config.colors.highlight : Config.colors.outlineGradientFade
                                    }
                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: win.selected = index
                                        onDoubleClicked: power.run(modelData)
                                    }
                                }
                            }
                        }
                    }

                    Row {
                        anchors.right: parent.right
                        anchors.rightMargin: 30
                        y: parent.height - 52
                        spacing: 22
                        PushButton { label: "Cancel"; onClicked: power.open = false }
                        PushButton { label: "OK"; isDefault: true; onClicked: power.run(win.current) }
                    }
                }
            }
        }
    }
}
