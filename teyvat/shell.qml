import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

ShellRoot {
    Hub {
        id: servicesRoot
    }
    Variants {
        model: Quickshell.screens
        Scope {
            id: desktop
            required property var modelData
            property var monitor: Hyprland.monitorFor(modelData)
            property bool selected: servicesRoot.output === modelData.name && servicesRoot.page !== ""
            PanelWindow {
                screen: desktop.modelData
                visible: servicesRoot.settings.wallpaper !== "" && backgroundImage.status !== Image.Error
                WlrLayershell.layer: WlrLayer.Background
                exclusionMode: ExclusionMode.Ignore
                anchors {
                    top: true
                    bottom: true
                    left: true
                    right: true
                }
                color: servicesRoot.theme.ink
                Image {
                    id: backgroundImage
                    anchors.fill: parent
                    source: servicesRoot.settings.wallpaper
                    clip: true
                    sourceSize.width: Math.ceil(width * desktop.modelData.devicePixelRatio)
                    asynchronous: true
                    fillMode: Image.PreserveAspectCrop
                    onStatusChanged: if (status === Image.Error)
                        servicesRoot.toast("Wallpaper unavailable", "Choose another image")
                }
            }
            PanelWindow {
                screen: desktop.modelData
                anchors {
                    top: true
                    left: true
                    right: true
                }
                implicitHeight: servicesRoot.settings.compact ? 32 : 42
                color: "transparent"
                Bar {
                    anchors.fill: parent
                    hub: servicesRoot
                    outputName: desktop.modelData.name
                    activeId: desktop.monitor?.activeWorkspace?.id ?? 0
                    occupied: Hyprland.workspaces.values.map(w => w.id)
                }
            }
            PanelWindow {
                screen: desktop.modelData
                visible: desktop.selected
                anchors {
                    top: true
                    left: true
                    bottom: true
                    right: true
                }
                WlrLayershell.layer: WlrLayer.Overlay
                WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
                color: "#44040814"
                MouseArea {
                    anchors.fill: parent
                    onClicked: servicesRoot.page = ""
                }
                Loader {
                    anchors.fill: parent
                    active: desktop.selected
                    focus: true
                    sourceComponent: Item {
                        MouseArea {
                            anchors.fill: parent
                            onClicked: servicesRoot.page = ""
                        }
                        Phone {
                            hub: servicesRoot
                        }
                    }
                    Keys.onEscapePressed: servicesRoot.page = ""
                }
            }
            PanelWindow {
                screen: desktop.modelData
                anchors {
                    top: true
                    bottom: true
                    left: true
                    right: true
                }
                WlrLayershell.layer: WlrLayer.Bottom
                exclusiveZone: 0
                color: "transparent"
                mask: Region {
                    Region {
                        item: widgets.cards[0]
                    }
                    Region {
                        item: widgets.cards[1]
                    }
                    Region {
                        item: widgets.cards[2]
                    }
                    Region {
                        item: widgets.cards[3]
                    }
                    Region {
                        item: widgets.cards[4]
                    }
                    Region {
                        item: widgets.cards[5]
                    }
                }
                DesktopCards {
                    id: widgets
                    anchors.fill: parent
                    hub: servicesRoot
                    outputName: desktop.modelData.name
                }
            }
            PanelWindow {
                screen: desktop.modelData
                anchors {
                    bottom: true
                }
                exclusiveZone: 0
                implicitWidth: widgets.edit ? 190 : 136
                implicitHeight: widgets.edit ? 42 : 25
                color: "transparent"
                visible: !desktop.selected
                Chip {
                    anchors.fill: parent
                    paletteSource: servicesRoot.theme
                    chosen: true
                    text: widgets.edit ? "✓   Finish editing" : servicesRoot.theme.glyph + "   " + Qt.formatTime(servicesRoot.now, "HH:mm") + "   ⌃"
                    onClicked: if (widgets.edit)
                        servicesRoot.editOutput = ""
                    else
                        servicesRoot.show("Home", desktop.modelData.name)
                }
            }
            PanelWindow {
                screen: desktop.modelData
                anchors {
                    top: true
                    right: true
                }
                margins {
                    top: 12
                    right: 12
                }
                implicitWidth: Math.min(356, desktop.modelData.width - 24)
                implicitHeight: 92
                exclusiveZone: 0
                WlrLayershell.layer: WlrLayer.Overlay
                visible: !!servicesRoot.banner && (Hyprland.focusedMonitor?.name ?? Quickshell.screens[0]?.name) === desktop.modelData.name
                color: "transparent"
                Rectangle {
                    anchors.fill: parent
                    radius: 14
                    color: servicesRoot.theme.panel
                    border.color: servicesRoot.theme.gold
                    Column {
                        anchors.fill: parent
                        anchors.margins: 14
                        spacing: 5
                        Text {
                            width: parent.width
                            text: "✦  " + servicesRoot.banner
                            textFormat: Text.PlainText
                            color: servicesRoot.theme.gold
                            font.bold: true
                            elide: Text.ElideRight
                        }
                        Text {
                            width: parent.width
                            text: servicesRoot.detail
                            textFormat: Text.PlainText
                            color: servicesRoot.theme.ivory
                            wrapMode: Text.Wrap
                            maximumLineCount: 2
                            elide: Text.ElideRight
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            servicesRoot.banner = "";
                            servicesRoot.show("Journal", desktop.modelData.name);
                        }
                    }
                }
            }
        }
    }
}
