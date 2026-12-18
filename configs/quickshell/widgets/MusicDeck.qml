import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import Quickshell.Services.Mpris
import QtQuick

import ".."

/* Music Deck: a draggable desktop widget styled after a vintage two-screen handheld.
 * Controls whatever media player is running (MPRIS: Spotify, browsers, mpv, ...).
 *  - drag it by the top strip; the position is remembered in settings.json
 *  - PIN keeps it above windows, otherwise it sits on the desktop
 *  - knob: scroll to change the player's volume · SRC: next player · SHF: shuffle
 */
PanelWindow {
    id: deck

    readonly property var st: Config.settings.musicDeck
    property int posX: st.x
    property int posY: st.y

    readonly property var players: Mpris.players.values
    property int playerIndex: 0
    readonly property var player: players.length > 0 ? players[Math.min(playerIndex, players.length - 1)] : null
    readonly property bool playing: player ? player.isPlaying : false

    readonly property color screenColor: Qt.darker(Config.colors.outline, 1.7)
    readonly property color phosphor: Qt.lighter(Config.colors.accent, 2.1)
    readonly property color phosphorDim: Qt.lighter(Config.colors.accent, 1.35)

    visible: st.shown
    color: "transparent"
    implicitWidth: 372
    implicitHeight: 368
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: st.pinned ? WlrLayer.Top : WlrLayer.Bottom
    WlrLayershell.namespace: "retroism-deck"
    anchors {
        top: true
        left: true
    }
    margins.left: posX
    margins.top: posY

    function pickPlaying() {
        for (let i = 0; i < players.length; i++) {
            if (players[i].isPlaying) {
                playerIndex = i;
                return;
            }
        }
        if (playerIndex >= players.length)
            playerIndex = 0;
    }
    onPlayersChanged: pickPlaying()
    Component.onCompleted: pickPlaying()

    function fmt(seconds) {
        if (!(seconds > 0))
            return "00:00";
        const s = Math.floor(seconds);
        const m = Math.floor(s / 60);
        const r = s % 60;
        return (m < 10 ? "0" : "") + m + ":" + (r < 10 ? "0" : "") + r;
    }
    function bar(fraction, cells) {
        const f = Math.max(0, Math.min(1, fraction || 0));
        const n = Math.round(f * cells);
        return "█".repeat(n) + "░".repeat(cells - n);
    }

    Timer {
        interval: 1000
        repeat: true
        running: deck.visible && deck.playing
        onTriggered: deck.player.positionChanged()
    }

    IpcHandler {
        target: "musicDeck"
        function toggle() {
            deck.st.shown = !deck.st.shown;
        }
        function pin() {
            deck.st.pinned = !deck.st.pinned;
        }
    }

    /*=== Reusable bits ===*/
    component Bevel: Item {
        // light top/left edge and dark bottom/right edge, inside a 1px outline
        property bool sunken: false
        anchors.fill: parent
        Rectangle { x: 1; y: 1; width: parent.width - 2; height: 1; color: parent.sunken ? Config.colors.shadow : Config.colors.highlight }
        Rectangle { x: 1; y: 1; width: 1; height: parent.height - 2; color: parent.sunken ? Config.colors.shadow : Config.colors.highlight }
        Rectangle { x: 1; y: parent.height - 2; width: parent.width - 2; height: 1; color: parent.sunken ? Config.colors.highlight : Config.colors.shadow }
        Rectangle { x: parent.width - 2; y: 1; width: 1; height: parent.height - 2; color: parent.sunken ? Config.colors.highlight : Config.colors.shadow }
    }

    component DeckButton: Item {
        id: btn
        property string icon: ""
        property string label: ""
        property bool dark: false
        property bool lit: false
        property bool enabledState: true
        property int iconSize: 22
        signal clicked
        width: 46
        height: 46
        opacity: enabledState ? 1 : 0.45

        // hard shadow under the key
        Rectangle { x: 2; y: 2; width: parent.width; height: parent.height; color: Config.colors.outline; visible: !area.pressed }
        Rectangle {
            x: area.pressed ? 2 : 0
            y: area.pressed ? 2 : 0
            width: parent.width
            height: parent.height
            color: btn.dark ? Config.colors.outline : (area.containsMouse ? Config.colors.highlight : Config.colors.base)
            border.width: 1
            border.color: Config.colors.outline
            Bevel { visible: !btn.dark; sunken: area.pressed }
            Text {
                anchors.centerIn: parent
                visible: btn.icon !== ""
                font.family: iconFont.name
                font.pixelSize: btn.iconSize
                text: btn.icon
                color: btn.dark ? (btn.lit ? deck.phosphor : Config.colors.base) : (btn.lit ? Config.colors.accent : Config.colors.outline)
            }
            Text {
                anchors.centerIn: parent
                visible: btn.icon === ""
                font.family: fontCharcoal.name
                font.pixelSize: 11
                text: btn.label
                color: btn.dark ? (btn.lit ? deck.phosphor : Config.colors.base) : (btn.lit ? Config.colors.accent : Config.colors.outline)
            }
        }
        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: if (btn.enabledState) btn.clicked()
        }
    }

    component Caption: Text {
        font.family: fontMonaco.name
        font.pixelSize: 9
        color: Config.colors.text
        horizontalAlignment: Text.AlignHCenter
    }

    component Screen: Rectangle {
        // dark glass inside a chunky bezel
        default property alias content: glass.data
        color: Config.colors.shadow
        border.width: 1
        border.color: Config.colors.outline
        Bevel { sunken: true }
        Rectangle {
            id: glass
            anchors.fill: parent
            anchors.margins: 9
            color: deck.screenColor
            border.width: 1
            border.color: Config.colors.outline
            clip: true
        }
    }

    /*=== Body ===*/
    Rectangle {
        // drop shadow
        x: 4; y: 4
        width: body.width; height: body.height
        color: Config.colors.outline
        opacity: 0.55
    }
    Rectangle {
        id: body
        width: parent.width - 4
        height: parent.height - 4
        color: Config.colors.base
        border.width: 1
        border.color: Config.colors.outline
        Bevel {}

        /*--- Top strip: brand + drag handle + pin ---*/
        Item {
            id: header
            x: 14; y: 10
            width: parent.width - 28
            height: 62

            MouseArea {
                id: dragArea
                anchors.fill: parent
                cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                property real pressX: 0
                property real pressY: 0
                onPressed: mouse => {
                    pressX = mouse.x;
                    pressY = mouse.y;
                }
                onPositionChanged: mouse => {
                    if (!pressed)
                        return;
                    const maxX = deck.screen.width - deck.implicitWidth;
                    const maxY = deck.screen.height - deck.implicitHeight;
                    deck.posX = Math.max(0, Math.min(maxX, deck.posX + mouse.x - pressX));
                    deck.posY = Math.max(36, Math.min(maxY, deck.posY + mouse.y - pressY));
                }
                onReleased: {
                    deck.st.x = deck.posX;
                    deck.st.y = deck.posY;
                }
            }

            Column {
                spacing: -2
                Text {
                    font.family: fontCharcoal.name
                    font.pixelSize: 24
                    font.letterSpacing: 3
                    font.bold: true
                    text: "RETROISM"
                    color: Config.colors.outline
                }
                Text {
                    font.family: fontCharcoal.name
                    font.pixelSize: 17
                    font.bold: true
                    text: "MD+"
                    color: Config.colors.outline
                }
                Text {
                    font.family: fontMonaco.name
                    font.pixelSize: 11
                    text: "music deck"
                    color: Config.colors.text
                }
            }

            // PIN: round lamp button
            Row {
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.topMargin: 2
                spacing: 6
                Caption { text: "PIN"; font.pixelSize: 10; anchors.verticalCenter: parent.verticalCenter }
                Rectangle {
                    width: 20; height: 20; radius: 10
                    color: deck.st.pinned ? Config.colors.urgent : Config.colors.shadow
                    border.width: 2
                    border.color: Config.colors.outline
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: deck.st.pinned = !deck.st.pinned
                    }
                }
            }
            // play lamp
            Row {
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 6
                spacing: 6
                Caption { text: "PLAY"; font.pixelSize: 10; anchors.verticalCenter: parent.verticalCenter }
                Rectangle {
                    width: 20; height: 14
                    color: deck.playing ? Config.colors.accent : Config.colors.outline
                    border.width: 2
                    border.color: Config.colors.outline
                }
            }
        }

        /*--- Two screens ---*/
        Row {
            id: screens
            x: 14
            y: header.y + header.height + 6
            spacing: 6
            Screen {
                width: (body.width - 28 - 6) / 2
                height: 138
                Column {
                    anchors.fill: parent
                    anchors.margins: 9
                    spacing: 6
                    Text {
                        width: parent.width
                        font.family: fontMonaco.name
                        font.pixelSize: 16
                        wrapMode: Text.Wrap
                        maximumLineCount: 4
                        elide: Text.ElideRight
                        color: deck.phosphor
                        text: deck.player ? (deck.player.trackTitle || "Untitled") : "No\nplayer."
                    }
                    Text {
                        width: parent.width
                        font.family: fontMonaco.name
                        font.pixelSize: 11
                        elide: Text.ElideRight
                        color: deck.phosphorDim
                        text: deck.player ? (deck.player.trackArtist || "") : ""
                    }
                }
            }
            Screen {
                width: (body.width - 28 - 6) / 2
                height: 138
                Column {
                    anchors.fill: parent
                    anchors.margins: 9
                    spacing: 5
                    Text {
                        width: parent.width
                        font.family: fontMonaco.name
                        font.pixelSize: 14
                        color: deck.phosphor
                        text: !deck.player ? "> IDLE" : (deck.playing ? "> PLAYING" : "= PAUSED")
                        Rectangle {
                            // blinking block cursor
                            x: parent.contentWidth + 5; y: 2
                            width: 8; height: parent.height - 4
                            color: deck.phosphor
                            visible: blink.on
                            Timer { id: blink; property bool on: true; interval: 550; repeat: true; running: deck.visible; onTriggered: on = !on }
                        }
                    }
                    Text {
                        width: parent.width
                        font.family: fontMonaco.name
                        font.pixelSize: 11
                        elide: Text.ElideRight
                        color: deck.phosphorDim
                        text: deck.player ? ("src: " + (deck.player.identity || "player")) : "start some music"
                    }
                    Item { width: 1; height: 6 }
                    Text {
                        width: parent.width
                        font.family: fontMonaco.name
                        font.pixelSize: 13
                        color: deck.phosphor
                        text: deck.player ? (deck.fmt(deck.player.position) + " / " + deck.fmt(deck.player.length)) : "--:-- / --:--"
                    }
                    Text {
                        width: parent.width
                        font.family: fontMonaco.name
                        font.pixelSize: 11
                        color: deck.phosphor
                        clip: true
                        text: deck.bar(deck.player && deck.player.length > 0 ? deck.player.position / deck.player.length : 0, 17)
                    }
                    Text {
                        width: parent.width
                        font.family: fontMonaco.name
                        font.pixelSize: 11
                        color: deck.phosphorDim
                        text: deck.player && deck.player.volumeSupported ? ("vol " + Math.round(deck.player.volume * 100) + "%") : ""
                    }
                }
            }
        }

        /*--- Knob, lamps, speaker, small keys ---*/
        Item {
            id: midRow
            x: 14
            y: screens.y + screens.height + 10
            width: parent.width - 28
            height: 40

            Rectangle {
                id: knob
                width: 36; height: 36; radius: 18
                anchors.verticalCenter: parent.verticalCenter
                color: Config.colors.outline
                border.width: 2
                border.color: Qt.darker(Config.colors.outline, 1.5)
                rotation: -135 + 270 * (deck.player && deck.player.volumeSupported ? deck.player.volume : 0.5)
                Rectangle { x: parent.width / 2 - 1.5; y: 4; width: 3; height: 10; color: Config.colors.highlight }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.SizeVerCursor
                    onWheel: wheel => {
                        if (deck.player && deck.player.volumeSupported && deck.player.canControl)
                            deck.player.volume = Math.max(0, Math.min(1, deck.player.volume + (wheel.angleDelta.y > 0 ? 0.05 : -0.05)));
                    }
                }
            }

            Row {
                x: 50
                anchors.verticalCenter: parent.verticalCenter
                spacing: 10
                Repeater {
                    model: [
                        { name: "SHF", on: deck.player ? deck.player.shuffleSupported && deck.player.shuffle : false },
                        { name: "LOP", on: deck.player ? deck.player.loopSupported && deck.player.loopState !== MprisLoopState.None : false },
                        { name: "PIN", on: deck.st.pinned }
                    ]
                    Column {
                        required property var modelData
                        spacing: 3
                        Rectangle {
                            width: 6; height: 12
                            anchors.horizontalCenter: parent.horizontalCenter
                            color: modelData.on ? Config.colors.accent : Config.colors.outline
                        }
                        Caption { text: modelData.name; font.pixelSize: 8 }
                    }
                }
            }

            // speaker grille
            Grid {
                x: 136
                anchors.verticalCenter: parent.verticalCenter
                columns: 16
                rowSpacing: 4
                columnSpacing: 4
                Repeater {
                    model: 16 * 4
                    Rectangle { width: 3; height: 3; radius: 1.5; color: Config.colors.outline; opacity: 0.75 }
                }
            }

            Row {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8
                DeckButton {
                    width: 34; height: 26; dark: true
                    label: "SRC"
                    enabledState: deck.players.length > 1
                    onClicked: deck.playerIndex = (deck.playerIndex + 1) % deck.players.length
                }
                DeckButton {
                    width: 34; height: 26; dark: true
                    label: "SHF"
                    lit: deck.player ? deck.player.shuffleSupported && deck.player.shuffle : false
                    enabledState: deck.player ? deck.player.shuffleSupported && deck.player.canControl : false
                    onClicked: deck.player.shuffle = !deck.player.shuffle
                }
            }
        }

        /*--- Transport keys in two framed groups ---*/
        Row {
            x: 14
            y: midRow.y + midRow.height + 12
            spacing: 8

            Rectangle {
                width: 204; height: 84
                color: "transparent"
                border.width: 1
                border.color: Config.colors.outline
                Bevel { sunken: true }
                Row {
                    x: 14; y: 10
                    spacing: 18
                    Column {
                        spacing: 6
                        DeckButton { icon: ""; enabledState: deck.player ? deck.player.canGoPrevious : false; onClicked: deck.player.previous() }
                        Caption { width: 46; text: "REW" }
                    }
                    Column {
                        spacing: 6
                        DeckButton {
                            icon: deck.playing ? "" : ""
                            lit: deck.playing
                            iconSize: 26
                            enabledState: deck.player ? deck.player.canTogglePlaying : false
                            onClicked: deck.player.togglePlaying()
                        }
                        Caption { width: 46; text: deck.playing ? "PAUSE" : "PLAY" }
                    }
                    Column {
                        spacing: 6
                        DeckButton { icon: ""; enabledState: deck.player ? deck.player.canGoNext : false; onClicked: deck.player.next() }
                        Caption { width: 46; text: "FF" }
                    }
                }
            }
            Rectangle {
                width: body.width - 28 - 204 - 8; height: 84
                color: "transparent"
                border.width: 1
                border.color: Config.colors.outline
                Bevel { sunken: true }
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 10
                    spacing: 14
                    Column {
                        spacing: 6
                        DeckButton { dark: true; icon: ""; enabledState: deck.player ? deck.player.canControl : false; onClicked: deck.player.stop() }
                        Caption { width: 46; text: "STOP" }
                    }
                    Column {
                        spacing: 6
                        DeckButton { dark: true; icon: ""; onClicked: deck.st.shown = false }
                        Caption { width: 46; text: "OFF" }
                    }
                }
            }
        }
    }
}
