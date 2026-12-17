import QtQuick

Rectangle {
    id: bar
    required property var hub
    required property string outputName
    required property int activeId
    required property var occupied
    color: hub.theme.ink
    Rectangle {
        width: parent.width
        height: 1
        anchors.bottom: parent.bottom
        color: bar.hub.theme.gold
        opacity: 0.6
    }
    component Key: Chip {
        paletteSource: bar.hub.theme
        height: bar.height - 6
        property string tab
        onClicked: if (tab)
            bar.hub.show(tab, bar.outputName)
    }
    Row {
        x: 6
        anchors.verticalCenter: parent.verticalCenter
        spacing: 4
        Key {
            text: bar.hub.theme.glyph + (bar.width > 980 ? "  " + bar.hub.theme.name : "")
            tab: "Apps"
        }
        Repeater {
            model: bar.width < 570 ? 0 : 7
            Key {
                required property int index
                width: 30
                text: ["✧", "◆", "ϟ", "❧", "◉", "✹", "❄"][index]
                contentItem: Text {
                    text: parent.text
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    color: parent.chosen ? bar.hub.theme.ink : ["#91e3cc", "#f0bf74", "#cba5ff", "#aed978", "#87caff", "#ff9277", "#c4edf7"][parent.index]
                    font.pixelSize: 17
                }
                chosen: bar.activeId === index + 1
                opacity: chosen || bar.occupied.includes(index + 1) ? 1 : 0.55
                onClicked: bar.hub.send("workspace", index + 1)
            }
        }
        Key {
            visible: bar.activeId > 7 || bar.width < 570
            text: String(bar.activeId)
            tab: "Control"
        }
    }
    Key {
        anchors.centerIn: parent
        visible: bar.width > 980
        text: Qt.formatDateTime(bar.hub.now, "ddd  d MMM   ·   HH:mm")
        tab: "Calendar"
    }
    Row {
        anchors.right: parent.right
        anchors.rightMargin: 6
        anchors.verticalCenter: parent.verticalCenter
        spacing: 4
        Key {
            visible: bar.width <= 980
            text: Qt.formatTime(bar.hub.now, "HH:mm")
            tab: "Calendar"
        }
        Key {
            visible: bar.width > 1430 && !!bar.hub.player
            width: 145
            text: "♫ " + (bar.hub.player?.trackTitle || "Media")
            tab: "Media"
        }
        Key {
            visible: bar.width > 1170
            text: "CPU " + (bar.hub.metrics.cpu || "—") + "   RAM " + (bar.hub.metrics.ram || "—")
            tab: "Control"
        }
        Key {
            visible: bar.width > 680
            text: "✦ " + bar.hub.notes.length
            tab: "Journal"
        }
        Key {
            width: bar.width > 900 ? 136 : 65
            text: (bar.hub.metrics.muted ? "Mute" : bar.hub.metrics.volume >= 0 ? bar.hub.metrics.volume + "%" : "☰") + (bar.width > 900 ? "  " + (bar.hub.metrics.battery || "") : "")
            tab: "Control"
        }
        Key {
            visible: bar.width > 440
            text: "⏻"
            tab: "Power"
        }
    }
}
