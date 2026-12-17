pragma ComponentBehavior: Bound
import QtQuick

Rectangle {
    id: phone
    required property var hub
    readonly property var t: hub.theme
    readonly property bool home: hub.page === "Home"
    readonly property bool wide: hub.page === "Settings" && parent.width > 660
    width: Math.min(parent.width - 24, wide ? 620 : 414)
    height: Math.min(parent.height - 20, wide ? 530 : 768)
    anchors.horizontalCenter: parent.horizontalCenter
    y: parent.height - height - 10
    radius: 36
    color: t.ink
    border.width: 2
    border.color: t.gold
    Behavior on width {
        NumberAnimation {
            duration: phone.hub.settings.motion ? 210 : 0
            easing.type: Easing.OutCubic
        }
    }
    Behavior on height {
        NumberAnimation {
            duration: phone.hub.settings.motion ? 210 : 0
            easing.type: Easing.OutCubic
        }
    }
    transform: Translate {
        id: lift
        NumberAnimation on y {
            from: phone.height
            to: 0
            duration: phone.hub.settings.motion ? 330 : 0
            easing.type: Easing.OutCubic
        }
    }
    MouseArea {
        anchors.fill: parent
    }
    Rectangle {
        width: 86
        height: 9
        radius: 6
        color: "#080e19"
        anchors.horizontalCenter: parent.horizontalCenter
        y: 13
    }
    Text {
        x: 26
        y: 9
        color: phone.t.ivory
        text: Qt.formatTime(phone.hub.now, "HH:mm")
        font.bold: true
    }
    Text {
        anchors.right: parent.right
        anchors.rightMargin: 24
        y: 9
        color: phone.t.accent
        text: "✦  " + phone.hub.notes.length + "   " + (phone.hub.metrics.battery || "").split(" ")[0]
    }
    Loader {
        anchors.fill: parent
        anchors.margins: 9
        anchors.topMargin: 33
        anchors.bottomMargin: 36
        focus: true
        sourceComponent: phone.home ? dashboard : tools
    }
    Component {
        id: tools
        DrawerPane {
            hub: phone.hub
        }
    }
    Component {
        id: dashboard
        Rectangle {
            radius: 26
            gradient: Gradient {
                GradientStop {
                    position: 0
                    color: phone.t.panel
                }
                GradientStop {
                    position: 1
                    color: phone.t.ink
                }
            }
            Flickable {
                anchors.fill: parent
                anchors.margins: 14
                clip: true
                contentHeight: tiles.height
                Column {
                    id: tiles
                    width: parent.width
                    spacing: 14
                    Text {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        color: phone.t.gold
                        font.family: "Noto Serif"
                        font.pixelSize: 21
                        text: phone.t.glyph + "   " + phone.t.name + "   " + phone.t.glyph
                    }
                    Text {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        color: phone.t.ivory
                        font.pixelSize: 42
                        text: Qt.formatTime(phone.hub.now, "HH:mm")
                    }
                    Text {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        color: phone.t.accent
                        text: Qt.formatDate(phone.hub.now, "dddd, d MMMM")
                    }
                    Grid {
                        columns: 3
                        spacing: 9
                        Repeater {
                            model: ["Apps", "Control", "Journal", "Media", "Calendar", "Wallpapers", "Widgets", "Settings", "Power"]
                            Rectangle {
                                id: tile
                                required property int index
                                required property string modelData
                                width: (tiles.width - 18) / 3
                                height: Math.min(94, width)
                                radius: 20
                                color: tap.containsMouse ? phone.t.panel : "#14ffffff"
                                border.color: tap.containsMouse ? phone.t.gold : "#31fff0ce"
                                Text {
                                    anchors.centerIn: parent
                                    anchors.verticalCenterOffset: -10
                                    text: ["✧", "☷", "✉", "♫", "◷", "▧", "◈", "⚙", "⏻"][tile.index]
                                    font.pixelSize: 26
                                    color: phone.t.gold
                                }
                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    anchors.bottom: parent.bottom
                                    anchors.bottomMargin: 10
                                    color: phone.t.ivory
                                    text: tile.modelData
                                    font.pixelSize: 12
                                }
                                MouseArea {
                                    id: tap
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    onClicked: phone.hub.show(tile.modelData, phone.hub.output)
                                }
                            }
                        }
                    }
                    Chip {
                        width: parent.width
                        paletteSource: phone.t
                        text: "⇄   Switch desktop"
                        onClicked: phone.hub.switcher()
                    }
                    Chip {
                        width: parent.width
                        visible: !!phone.hub.player
                        paletteSource: phone.t
                        text: "♫   " + (phone.hub.player?.trackTitle || "Media")
                        onClicked: phone.hub.page = "Media"
                    }
                }
            }
        }
    }
    MouseArea {
        width: 148
        height: 34
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        onClicked: phone.hub.page = phone.home ? "" : "Home"
        Rectangle {
            anchors.centerIn: parent
            width: 94
            height: 5
            radius: 3
            color: phone.t.gold
        }
    }
}
