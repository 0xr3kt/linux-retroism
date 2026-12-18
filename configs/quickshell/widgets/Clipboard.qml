import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import QtQuick
import QtQuick.Controls.Basic

import ".."
import "../popups" as Popups

/* Local addition: clipboard history (cliphist) with picture previews.
 *   open/close:  qs -c retroism ipc call clipboard toggle   (bound to Super+V)
 *   type to filter · Up/Down · Enter or click = copy · Delete = remove entry · Esc = close
 * Nothing runs while it is closed: the window and the list only exist while it is open. */
Scope {
    id: board
    property bool open: false
    property var entries: []      // { id, text, image, info }
    property var ready: ({})      // id -> true once its picture file exists
    readonly property string cacheDir: Quickshell.env("HOME") + "/.cache/retroism-clip"

    IpcHandler {
        target: "clipboard"
        function toggle() {
            board.open ? board.close() : board.show();
        }
    }

    function show() {
        entries = [];
        ready = ({});
        open = true;
        lister.running = true;
    }
    function close() {
        open = false;
        lister.running = false;
    }
    function copy(entry) {
        Quickshell.execDetached(["sh", "-c", "cliphist decode " + entry.id + " | wl-copy"]);
        close();
    }
    function remove(entry) {
        Quickshell.execDetached(["sh", "-c", "cliphist list | grep -m1 -P '^" + entry.id + "\\t' | cliphist delete; rm -f '" + cacheDir + "/" + entry.id + ".img'"]);
        entries = entries.filter(e => e.id !== entry.id);
    }

    // One short-lived process per opening: prints the list, then writes the pictures of the
    // newest entries to the cache (skipping ones already there) and reports each as it is ready.
    Process {
        id: lister
        property var pending: []
        command: ["sh", "-c", `
            dir="$1"; mkdir -p "$dir"
            list=$(cliphist list | head -n 200)
            printf '%s\\n' "$list" | sed 's/^/L\\t/'
            echo E
            ids=$(printf '%s\\n' "$list" | grep -P '^\\d+\\t\\[\\[ binary data .* \\]\\]$' | cut -f1)
            for f in "$dir"/*.img; do
                [ -e "$f" ] || continue
                b=$(basename "$f" .img)
                printf '%s\\n' "$ids" | grep -qx "$b" || rm -f "$f"
            done
            for id in $ids; do
                f="$dir/$id.img"
                [ -s "$f" ] || cliphist decode "$id" > "$f" 2>/dev/null
                echo "R\t$id"
            done
        `, "sh", board.cacheDir]
        stdout: SplitParser {
            onRead: line => {
                if (line.startsWith("L\t")) {
                    const rest = line.substring(2);
                    const tab = rest.indexOf("\t");
                    if (tab < 1)
                        return;
                    const id = rest.substring(0, tab);
                    const text = rest.substring(tab + 1);
                    const m = text.match(/^\[\[ binary data (.+) (\w+) (\d+)x(\d+) \]\]$/);
                    lister.pending.push(m ? { id: id, text: "picture " + m[2] + " " + m[3] + "x" + m[4], image: true, info: m[2] + " · " + m[3] + "×" + m[4] + " · " + m[1] } : { id: id, text: text, image: false, info: "" });
                } else if (line === "E") {
                    board.entries = lister.pending;
                    lister.pending = [];
                } else if (line.startsWith("R\t")) {
                    const r = Object.assign({}, board.ready);
                    r[line.substring(2)] = true;
                    board.ready = r;
                }
            }
        }
    }

    LazyLoader {
        active: board.open
        PanelWindow {
            id: win
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "retroism-clipboard"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }

            property string query: ""
            readonly property var shown: {
                const q = query.toLowerCase();
                return q === "" ? board.entries : board.entries.filter(e => e.text.toLowerCase().includes(q));
            }
            property int selected: 0
            onShownChanged: selected = 0

            // click outside closes
            MouseArea {
                anchors.fill: parent
                onClicked: board.close()
            }

            Rectangle {
                // hard drop shadow
                x: box.x + 5; y: box.y + 5
                width: box.width; height: box.height
                color: Config.colors.outline
                opacity: 0.55
            }
            Item {
                id: box
                width: 560
                height: Math.min(620, win.height - 120)
                anchors.centerIn: parent
                MouseArea { anchors.fill: parent } // swallow clicks inside

                Popups.PopupWindowFrame {
                    windowTitle: "Clipboard"
                    windowTitleIcon: ""
                    windowTitleDecorationWidth: 200
                    border.width: 1
                    border.color: Config.colors.outline

                    // search field
                    Rectangle {
                        id: searchBox
                        x: 14; y: 36
                        width: parent.width - 28
                        height: 36
                        color: Config.colors.highlight
                        border.width: 1
                        border.color: Config.colors.outline
                        Text {
                            x: 8
                            anchors.verticalCenter: parent.verticalCenter
                            font.family: iconFont.name
                            font.pixelSize: 20
                            text: ""
                            color: Config.colors.outline
                        }
                        TextField {
                            id: search
                            x: 34
                            width: parent.width - 42
                            anchors.verticalCenter: parent.verticalCenter
                            font.family: fontMonaco.name
                            font.pixelSize: 15
                            color: Config.colors.text
                            selectionColor: Config.colors.accent
                            selectedTextColor: Config.colors.highlight
                            placeholderText: "type to filter (try: picture)"
                            placeholderTextColor: Config.colors.outlineGradientFade
                            background: Item {}
                            focus: true
                            Component.onCompleted: forceActiveFocus()
                            onTextChanged: win.query = text
                            Keys.onEscapePressed: board.close()
                            Keys.onDownPressed: {
                                win.selected = Math.min(win.selected + 1, win.shown.length - 1);
                                list.positionViewAtIndex(win.selected, ListView.Contain);
                            }
                            Keys.onUpPressed: {
                                win.selected = Math.max(win.selected - 1, 0);
                                list.positionViewAtIndex(win.selected, ListView.Contain);
                            }
                            Keys.onDeletePressed: event => {
                                if (text === "" && win.shown.length > 0)
                                    board.remove(win.shown[win.selected]);
                                else
                                    event.accepted = false;
                            }
                            onAccepted: if (win.shown.length > 0) board.copy(win.shown[win.selected])
                        }
                    }

                    // list
                    Rectangle {
                        x: 14
                        y: searchBox.y + searchBox.height + 8
                        width: parent.width - 28
                        height: parent.height - y - 34
                        color: "transparent"
                        border.width: 1
                        border.color: Config.colors.outline
                        clip: true

                        ListView {
                            id: list
                            anchors.fill: parent
                            anchors.margins: 6
                            model: win.shown
                            spacing: 6
                            clip: true
                            boundsBehavior: Flickable.StopAtBounds
                            cacheBuffer: 200

                            delegate: Rectangle {
                                required property var modelData
                                required property int index
                                readonly property bool current: index === win.selected
                                width: list.width
                                height: modelData.image ? 112 : 38
                                color: current ? Config.colors.accent : (hover.hovered ? Config.colors.shadow : Config.colors.highlight)
                                border.width: 1
                                border.color: Config.colors.outline

                                // text entry
                                Text {
                                    visible: !modelData.image
                                    anchors.fill: parent
                                    anchors.leftMargin: 10
                                    anchors.rightMargin: 10
                                    verticalAlignment: Text.AlignVCenter
                                    font.family: fontMonaco.name
                                    font.pixelSize: 13
                                    elide: Text.ElideRight
                                    maximumLineCount: 1
                                    textFormat: Text.PlainText
                                    text: modelData.text
                                    color: current ? Config.colors.highlight : Config.colors.text
                                }
                                // picture entry
                                Rectangle {
                                    visible: modelData.image
                                    x: 6; y: 6
                                    width: 170; height: 100
                                    color: Config.colors.shadow
                                    border.width: 1
                                    border.color: Config.colors.outline
                                    Image {
                                        anchors.fill: parent
                                        anchors.margins: 2
                                        fillMode: Image.PreserveAspectFit
                                        asynchronous: true
                                        cache: false
                                        sourceSize.width: 340
                                        sourceSize.height: 200
                                        source: modelData.image && board.ready[modelData.id] ? "file://" + board.cacheDir + "/" + modelData.id + ".img" : ""
                                    }
                                }
                                Column {
                                    visible: modelData.image
                                    x: 188
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: 4
                                    Text {
                                        font.family: fontCharcoal.name
                                        font.pixelSize: 15
                                        text: "Picture"
                                        color: current ? Config.colors.highlight : Config.colors.text
                                    }
                                    Text {
                                        font.family: fontMonaco.name
                                        font.pixelSize: 12
                                        text: modelData.info
                                        color: current ? Config.colors.highlight : Config.colors.outlineGradientFade
                                    }
                                }
                                HoverHandler {
                                    id: hover
                                    cursorShape: Qt.PointingHandCursor
                                }
                                TapHandler {
                                    onTapped: board.copy(modelData)
                                }
                            }
                        }
                        Text {
                            anchors.centerIn: parent
                            visible: win.shown.length === 0
                            font.family: fontMonaco.name
                            font.pixelSize: 14
                            text: board.entries.length === 0 ? "loading..." : "nothing matches"
                            color: Config.colors.outlineGradientFade
                        }
                    }

                    Text {
                        x: 14
                        y: parent.height - 26
                        font.family: fontMonaco.name
                        font.pixelSize: 11
                        text: "Enter copy · Del remove · Esc close · " + win.shown.length + " items"
                        color: Config.colors.outlineGradientFade
                    }
                }
            }
        }
    }
}
