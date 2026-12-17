import QtQuick
import QtQuick.Controls

Button {
    id: button
    required property var paletteSource
    property bool chosen
    implicitHeight: 34
    implicitWidth: Math.max(34, contentItem.implicitWidth + 20)
    padding: 5
    opacity: enabled ? 1 : 0.48
    contentItem: Text {
        text: button.text
        textFormat: Text.PlainText
        color: button.chosen ? button.paletteSource.ink : button.paletteSource.ivory
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        font.pixelSize: 13
        elide: Text.ElideRight
    }
    background: Rectangle {
        radius: height / 2
        color: button.chosen ? button.paletteSource.accent : button.hovered ? "#32ffffff" : "#0fffffff"
        border.color: button.visualFocus || button.hovered ? button.paletteSource.gold : "transparent"
    }
}
