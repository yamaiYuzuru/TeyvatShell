pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: board
    required property var hub
    required property string outputName
    readonly property var t: hub.theme
    readonly property var prefs: hub.settings
    readonly property var layout: prefs.layouts?.[outputName] || {}
    readonly property bool edit: hub.editOutput === outputName
    readonly property var cards: [clock, month, sound, stats, note, photo]
    function save(key, obj) {
        const layouts = Object.assign({}, prefs.layouts || {});
        layouts[outputName] = Object.assign({}, layout, {
            [key]: obj
        });
        hub.change("layouts", layouts);
    }
    component Label: Text {
        color: board.t.ivory
        textFormat: Text.PlainText
        elide: Text.ElideRight
        font.pixelSize: 14
    }
    component Card: Rectangle {
        id: card
        required property int slot
        required property int baseHeight
        readonly property string title: board.hub.widgetNames[slot]
        readonly property var pos: board.layout[title] || {}
        readonly property real factor: Math.min(pos.size || 1, board.width / 260, board.height / baseHeight)
        readonly property real maxX: Math.max(0, board.width - width)
        readonly property real maxY: Math.max(0, board.height - height)
        property real dx: 0
        property real dy: 0
        visible: pos.enabled ?? (slot === 0)
        width: visible ? 260 * factor : 0
        height: visible ? baseHeight * factor : 0
        x: Math.min(maxX, Math.max(0, (pos.x ?? (slot % 2 ? 0.96 : 0.04)) * maxX + dx))
        y: Math.min(maxY, Math.max(0, (pos.y ?? [.05, .05, .43, .54, .91, .94][slot]) * maxY + dy))
        color: Qt.alpha(board.t.ink, board.prefs.opacity / 110)
        radius: 18
        border.color: board.edit ? board.t.accent : Qt.alpha(board.t.gold, 0.65)
        clip: true
        default property alias content: inside.data
        property Item holder: Item {
            id: inside
            parent: card
            width: 260
            height: card.baseHeight
            scale: card.factor
            transformOrigin: Item.TopLeft
            enabled: !board.edit
        }
        property Item controls: Rectangle {
            parent: card
            anchors.fill: parent
            z: 5
            visible: board.edit
            radius: 18
            color: "#99101b2a"
            MouseArea {
                id: drag
                anchors.fill: parent
                property point origin
                onPressed: mouse => origin = mapToItem(board, mouse.x, mouse.y)
                onPositionChanged: mouse => {
                    if (!pressed)
                        return;
                    const point = mapToItem(board, mouse.x, mouse.y);
                    card.dx = point.x - origin.x;
                    card.dy = point.y - origin.y;
                }
                onReleased: {
                    const next = Object.assign({}, card.pos, {
                        x: card.x / Math.max(1, card.maxX),
                        y: card.y / Math.max(1, card.maxY)
                    });
                    card.dx = 0;
                    card.dy = 0;
                    board.save(card.title, next);
                }
                onCanceled: {
                    card.dx = 0;
                    card.dy = 0;
                }
            }
            Column {
                anchors.centerIn: parent
                spacing: 6
                Label {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "✦  " + card.title + "  ·  Drag"
                    color: board.t.gold
                }
                Row {
                    spacing: 5
                    Repeater {
                        model: ["−", "+", "×"]
                        Chip {
                            required property int index
                            required property string modelData
                            text: modelData
                            paletteSource: board.t
                            onClicked: board.save(card.title, Object.assign({}, card.pos, index === 2 ? {
                                enabled: false
                            } : {
                                size: Math.min(1.6, Math.max(.75, (card.pos.size || 1) + (index ? 0.1 : -0.1)))
                            }))
                        }
                    }
                }
            }
        }
    }
    Card {
        id: clock
        slot: 0
        baseHeight: 138
        Column {
            anchors.centerIn: parent
            spacing: 3
            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                text: board.t.glyph + "  " + board.t.name + "  " + board.t.glyph
                color: board.t.gold
                font.family: "Noto Serif"
            }
            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatTime(board.hub.now, "HH:mm")
                font.pixelSize: 43
            }
            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatDate(board.hub.now, "dddd, d MMMM")
                color: board.t.accent
            }
        }
        MouseArea {
            anchors.fill: parent
            onClicked: board.hub.show("Calendar", board.outputName)
        }
    }
    Card {
        id: month
        slot: 1
        baseHeight: 226
        property date first: new Date(board.hub.now.getFullYear(), board.hub.now.getMonth(), 1)
        Label {
            x: 18
            y: 14
            text: "◈   " + Qt.formatDate(board.hub.now, "MMMM yyyy")
            color: board.t.gold
            font.pixelSize: 17
        }
        Grid {
            x: 18
            y: 48
            columns: 7
            Repeater {
                model: 49
                Label {
                    required property int index
                    property date dateValue: new Date(month.first.getFullYear(), month.first.getMonth(), index - 6 - (month.first.getDay() + 6) % 7)
                    width: 32
                    height: 24
                    horizontalAlignment: Text.AlignHCenter
                    text: index < 7 ? "MTWTFSS"[index] : dateValue.getDate()
                    opacity: index < 7 || dateValue.getMonth() === month.first.getMonth() ? 1 : .3
                    font.bold: index >= 7 && dateValue.toDateString() === board.hub.now.toDateString()
                    color: index < 7 ? board.t.gold : font.bold ? board.t.accent : board.t.ivory
                }
            }
        }
        MouseArea {
            anchors.fill: parent
            onClicked: board.hub.show("Calendar", board.outputName)
        }
    }
    Card {
        id: sound
        slot: 2
        baseHeight: 136
        property var p: board.hub.player
        Image {
            x: 14
            y: 14
            width: 54
            height: 54
            fillMode: Image.PreserveAspectCrop
            clip: true
            asynchronous: true
            sourceSize.width: 120
            source: sound.p?.trackArtUrl || ""
        }
        Label {
            x: 76
            y: 17
            width: 165
            text: sound.p?.trackTitle || "No player"
            color: board.t.gold
        }
        Label {
            x: 76
            y: 42
            width: 165
            text: sound.p?.trackArtist || ""
        }
        Row {
            y: 84
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 8
            enabled: !!sound.p
            Chip {
                text: "‹‹"
                paletteSource: board.t
                onClicked: sound.p.previous()
            }
            Chip {
                text: sound.p?.isPlaying ? "Pause" : "Play"
                paletteSource: board.t
                onClicked: sound.p.togglePlaying()
            }
            Chip {
                text: "››"
                paletteSource: board.t
                onClicked: sound.p.next()
            }
        }
    }
    Card {
        id: stats
        slot: 3
        baseHeight: 144
        Column {
            x: 18
            y: 13
            spacing: 7
            Repeater {
                model: ["CPU", "RAM", "GPU", "Temp", "Battery"]
                Row {
                    required property string modelData
                    Label {
                        width: 86
                        text: parent.modelData
                        color: board.t.gold
                    }
                    Label {
                        width: 140
                        text: board.hub.metrics[parent.modelData.toLowerCase()] || "—"
                    }
                }
            }
        }
        MouseArea {
            anchors.fill: parent
            onClicked: board.hub.show("Control", board.outputName)
        }
    }
    Card {
        id: note
        slot: 4
        baseHeight: 150
        Label {
            x: 16
            y: 14
            text: "✧  Traveler’s notes"
            color: board.t.gold
        }
        Label {
            x: 16
            y: 42
            width: 228
            height: 92
            wrapMode: Text.Wrap
            text: board.prefs.memo || "Click to write a note…"
        }
        MouseArea {
            anchors.fill: parent
            onClicked: board.hub.show("Widgets", board.outputName)
        }
    }
    Card {
        id: photo
        slot: 5
        baseHeight: 166
        Label {
            anchors.centerIn: parent
            text: "Choose a photo"
            visible: !board.prefs.photo
        }
        Image {
            anchors.fill: parent
            anchors.margins: 7
            source: board.prefs.photo || ""
            sourceSize.width: 520
            asynchronous: true
            fillMode: Image.PreserveAspectCrop
            clip: true
        }
        MouseArea {
            anchors.fill: parent
            onClicked: board.hub.show("Widgets", board.outputName)
        }
    }
}
