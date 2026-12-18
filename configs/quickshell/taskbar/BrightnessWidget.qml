import Quickshell
import QtQuick
import ".."

// Local addition: screen brightness in the bar. Scroll = change.
Item {
    id: root
    implicitWidth: row.width
    implicitHeight: 18
    visible: Brightness.ready

    Row {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        spacing: 4
        Text {
            anchors.verticalCenter: parent.verticalCenter
            font.family: iconFont.name
            font.pixelSize: 16
            text: Brightness.icon
            color: Config.colors.outline
        }
        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 1
            Repeater {
                model: 10
                Rectangle {
                    required property int index
                    width: 3
                    height: 11
                    color: (index + 1) * 10 <= Brightness.percent + 4 ? Config.colors.accent : Config.colors.base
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
            text: Brightness.percent + "%"
            color: Config.colors.text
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
        cursorShape: Qt.PointingHandCursor
        onWheel: wheel => Brightness.change(wheel.angleDelta.y > 0 ? 5 : -5)
    }
}
