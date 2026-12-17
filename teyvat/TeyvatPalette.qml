import QtQuick

QtObject {
    property int region: 0
    readonly property var regions: [["Mondstadt", "✧", "#102438", "#1e4051", "#8ae1ca", "#dec794"], ["Liyue", "◆", "#211f31", "#49323a", "#ffc275", "#e5ba79"], ["Inazuma", "✦", "#171730", "#382c56", "#cca8ff", "#e1bd97"], ["Sumeru", "❧", "#10272c", "#214438", "#b4da85", "#d4bf75"], ["Fontaine", "◈", "#0a1c39", "#183c64", "#8cd6ff", "#e5ca93"], ["Natlan", "✹", "#281c2b", "#552d36", "#ff9272", "#f3bd76"], ["Snezhnaya", "❄", "#132238", "#31455e", "#ccefff", "#d0dbe2"], ["Nod-Krai", "☾", "#10162e", "#282c51", "#b3afff", "#c4d6ee"]]
    readonly property var current: regions[region]
    readonly property string name: current[0]
    readonly property string glyph: current[1]
    readonly property color ink: current[2]
    readonly property color panel: current[3]
    readonly property color accent: current[4]
    readonly property color gold: current[5]
    readonly property color ivory: "#fff4dd"
}
