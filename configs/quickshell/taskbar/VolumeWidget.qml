import Quickshell
import QtQuick
import ".."

// Local addition: volume in the bar. Scroll = change, click = mute, right click = mixer.
Item {
    id: root
    implicitWidth: row.width
    implicitHeight: 18
    opacity: Audio.ready ? 1 : 0.4

    Row {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        spacing: 4
        Text {
            anchors.verticalCenter: parent.verticalCenter
            font.family: iconFont.name
            font.pixelSize: 16
            text: Audio.icon
            color: Audio.muted ? Config.colors.urgent : Config.colors.outline
        }
        // ten little bars, 10% each
        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 1
            Repeater {
                model: 10
                Rectangle {
                    required property int index
                    width: 3
                    height: 11
                    color: (index + 1) * 10 <= Audio.percent + 4 && !Audio.muted ? Config.colors.accent : Config.colors.base
                    border.width: 1
                    border.color: Config.colors.outline
                }
            }
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            width: 30
            font.family: fontMonaco.name
            font.pixelSize: Config.settings.bar.fontSize
            horizontalAlignment: Text.AlignRight
            text: Audio.muted ? "off" : Audio.percent + "%"
            color: Audio.percent > 100 && !Audio.muted ? Config.colors.urgent : Config.colors.text
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            font.family: fontMonaco.name
            font.pixelSize: Config.settings.bar.fontSize
            text: "|"
            color: Config.colors.text
        }
    }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: mouse => {
            if (mouse.button === Qt.RightButton)
                Quickshell.execDetached(["sh", "-c", "pavucontrol-qt || pavucontrol"]);
            else
                Audio.toggleMute();
        }
        onWheel: wheel => Audio.change(wheel.angleDelta.y > 0 ? 0.02 : -0.02)
    }
}
