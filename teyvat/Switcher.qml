import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland

ShellRoot {
    PanelWindow {
        id: host
        screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) || Quickshell.screens[0]
        implicitWidth: Math.min(380, screen.width - 20)
        implicitHeight: 348
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        TeyvatPalette {
            id: colors
        }
        Process {
            id: job
            stderr: SplitParser {
                onRead: line => status.text = line
            }
            onExited: (code, result) => {
                if (code === 0)
                    Qt.quit();
                else if (status.text === "Switching…")
                    status.text = "Switch failed. Check the shell log.";
            }
        }
        Rectangle {
            anchors.fill: parent
            color: colors.ink
            radius: 24
            border.color: colors.gold
            focus: true
            Keys.onEscapePressed: if (!job.running)
                Qt.quit()
            Column {
                anchors.fill: parent
                anchors.margins: 22
                spacing: 12
                Text {
                    text: "✧   Desktop"
                    font.family: "Noto Serif"
                    font.pixelSize: 23
                    color: colors.gold
                }
                Repeater {
                    model: ["TeyvatShell", "SekaiPop", "Hyprland only"]
                    Chip {
                        required property int index
                        required property string modelData
                        text: modelData
                        width: parent.width
                        height: 40
                        paletteSource: colors
                        enabled: !job.running
                        onClicked: {
                            status.text = "Switching…";
                            job.command = ["python3", decodeURIComponent(Qt.resolvedUrl("switch.py").toString().slice(7)), ["teyvat", "sekaipop", "hyprland"][index]];
                            job.running = true;
                        }
                    }
                }
                Text {
                    id: status
                    width: parent.width
                    height: 56
                    wrapMode: Text.Wrap
                    maximumLineCount: 3
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                    color: colors.ivory
                    text: "Current session only. Your apps stay open."
                }
                Chip {
                    text: "Cancel"
                    paletteSource: colors
                    enabled: !job.running
                    onClicked: Qt.quit()
                }
            }
        }
    }
}
