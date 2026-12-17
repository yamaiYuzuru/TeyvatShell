pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls

Rectangle {
    id: pane
    required property var hub
    readonly property var t: hub.theme
    readonly property var d: hub.metrics
    readonly property var pref: hub.settings
    readonly property var pages: ["Apps", "Control", "Journal", "Media", "Calendar", "Wallpapers", "Settings", "Power"]
    readonly property real span: width - 40
    radius: 20
    border.color: t.gold
    gradient: Gradient {
        GradientStop {
            position: 0
            color: Qt.alpha(pane.t.panel, pane.pref.opacity / 100)
        }
        GradientStop {
            position: 1
            color: Qt.alpha(pane.t.ink, pane.pref.opacity / 100)
        }
    }
    focus: true
    Canvas {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 18
        width: 165
        height: 124
        opacity: 0.23
        property int phase: pane.t.region
        onPhaseChanged: requestPaint()
        onPaint: {
            const c = getContext("2d");
            c.clearRect(0, 0, width, height);
            c.strokeStyle = pane.t.gold;
            c.fillStyle = pane.t.accent;
            c.beginPath();
            for (let i = 0; i < 6; i++) {
                const x = 10 + i * 28, y = 60 + 40 * Math.sin(i * 1.6 + phase);
                if (i === 0)
                    c.moveTo(x, y);
                else
                    c.lineTo(x, y);
                c.fillRect(x - 2, y - 2, 4, 4);
            }
            c.stroke();
        }
    }
    MouseArea {
        anchors.fill: parent
    }
    component ActionChip: Chip {
        paletteSource: pane.t
    }
    component Line: Text {
        width: pane.span
        color: pane.t.ivory
        textFormat: Text.PlainText
        wrapMode: Text.Wrap
        font.pixelSize: 14
    }
    component Heading: Line {
        color: pane.t.gold
        font.family: "Noto Serif"
        font.pixelSize: 19
        topPadding: 6
    }
    component Stack: Column {
        width: pane.span
        spacing: 10
    }
    component Level: Slider {
        width: pane.span
        from: 0
        to: 100
        stepSize: 1
        palette.highlight: pane.t.accent
        live: false
    }
    Column {
        x: 20
        y: 14
        spacing: 10
        Row {
            spacing: 6
            Heading {
                width: pane.span - 42
                text: pane.t.glyph + "   " + pane.hub.page + "   ·   " + pane.t.name
                elide: Text.ElideRight
                maximumLineCount: 1
            }
            ActionChip {
                text: "×"
                width: 36
                onClicked: pane.hub.page = ""
            }
        }
        Grid {
            columns: 4
            spacing: 4
            Repeater {
                model: pane.pages
                ActionChip {
                    required property string modelData
                    text: modelData
                    width: (pane.span - 12) / 4
                    chosen: pane.hub.page === text
                    onClicked: pane.hub.page = text
                }
            }
        }
        Rectangle {
            width: pane.span
            height: 1
            color: pane.t.gold
            opacity: 0.5
        }
        Flickable {
            id: scroll
            width: pane.span
            height: Math.max(1, pane.height - y - 34)
            contentWidth: width
            contentHeight: body.height
            boundsBehavior: Flickable.StopAtBounds
            clip: true
            ScrollBar.vertical: ScrollBar {}
            Loader {
                id: body
                width: pane.span
                focus: true
                sourceComponent: pane.hub.page === "Widgets" ? widgetsPage : [apps, control, journal, media, calendar, walls, settings, power][pane.pages.indexOf(pane.hub.page)] || null
                onLoaded: {
                    scroll.contentY = 0;
                    enter.restart();
                }
                NumberAnimation {
                    id: enter
                    target: body
                    property: "opacity"
                    from: 0.3
                    to: 1
                    duration: pane.pref.motion ? 160 : 0
                }
            }
        }
    }
    Component {
        id: apps
        Stack {
            id: launch
            readonly property var matches: pane.hub.apps.filter(a => a.name.toLowerCase().includes(search.text.trim().toLowerCase())).sort((a, b) => a.name.localeCompare(b.name))
            function run(entry) {
                if (entry) {
                    pane.hub.page = "";
                    entry.execute();
                }
            }
            TextField {
                id: search
                width: pane.span
                height: 42
                color: pane.t.ivory
                placeholderText: "Search applications…"
                placeholderTextColor: pane.t.gold
                background: Rectangle {
                    color: pane.t.ink
                    radius: 10
                    border.color: pane.t.gold
                }
                Component.onCompleted: forceActiveFocus()
                Keys.onDownPressed: list.incrementCurrentIndex()
                Keys.onUpPressed: list.decrementCurrentIndex()
                onAccepted: launch.run(launch.matches[list.currentIndex])
                onTextChanged: list.currentIndex = 0
            }
            ListView {
                id: list
                width: pane.span
                height: Math.max(80, scroll.height - 52)
                clip: true
                model: launch.matches
                delegate: ActionChip {
                    id: app
                    required property var modelData
                    width: pane.span
                    height: 46
                    chosen: ListView.isCurrentItem
                    text: modelData.name
                    leftPadding: 48
                    Image {
                        x: 10
                        anchors.verticalCenter: parent.verticalCenter
                        width: 28
                        height: 28
                        asynchronous: true
                        source: pane.hub.icon(app.modelData.icon)
                    }
                    onClicked: launch.run(modelData)
                }
            }
            Line {
                visible: !launch.matches.length
                text: "No matching applications"
            }
        }
    }
    Component {
        id: control
        Stack {
            Heading {
                text: "Connections"
            }
            Line {
                text: pane.d.network || "Checking network…"
            }
            Flow {
                width: pane.span
                spacing: 6
                ActionChip {
                    text: "Wi-Fi · " + (pane.d.wifi || "—")
                    chosen: pane.d.wifi === "enabled"
                    onClicked: pane.hub.send("wifi")
                }
                ActionChip {
                    text: "Bluetooth · " + (pane.d.bluetooth || "—")
                    chosen: pane.d.bluetooth === "on"
                    onClicked: pane.hub.send("bluetooth")
                }
                ActionChip {
                    text: "Networks"
                    onClicked: pane.hub.start("nm-connection-editor")
                }
                ActionChip {
                    text: "Pair devices"
                    onClicked: pane.hub.start("blueman-manager")
                }
            }
            Heading {
                text: "Sound   " + (pane.d.volume >= 0 ? pane.d.volume + "%" : "—")
            }
            Level {
                enabled: pane.d.volume >= 0
                value: Math.max(0, pane.d.volume)
                onMoved: if (!pressed)
                    pane.hub.send("volume", value)
                onPressedChanged: if (!pressed)
                    pane.hub.send("volume", Math.round(visualPosition * 100))
            }
            Flow {
                width: pane.span
                spacing: 6
                ActionChip {
                    text: pane.d.muted ? "Unmute" : "Mute"
                    onClicked: pane.hub.send("mute")
                }
                ActionChip {
                    text: "Mic · " + (pane.d.microphone || "—")
                    onClicked: pane.hub.send("mic")
                }
                ActionChip {
                    text: "Mixer"
                    onClicked: pane.hub.start("pavucontrol")
                }
            }
            Heading {
                text: "Brightness   " + (pane.d.light >= 0 ? pane.d.light + "%" : "—")
            }
            Level {
                enabled: pane.d.light >= 0
                value: Math.max(0, pane.d.light)
                onMoved: if (!pressed)
                    pane.hub.send("light", value)
                onPressedChanged: if (!pressed)
                    pane.hub.send("light", Math.round(visualPosition * 100))
            }
            Heading {
                text: "System"
            }
            Grid {
                columns: 2
                spacing: 8
                Repeater {
                    model: ["CPU", "GPU", "RAM", "Temp", "Battery"]
                    Line {
                        required property string modelData
                        width: (pane.span - 8) / 2
                        text: modelData + "    " + (pane.d[modelData.toLowerCase()] || "—")
                    }
                }
            }
        }
    }
    Component {
        id: journal
        Stack {
            ActionChip {
                text: pane.pref.dnd ? "Resume alerts" : "Do not disturb"
                chosen: pane.pref.dnd
                onClicked: pane.hub.change("dnd", !pane.pref.dnd)
            }
            ActionChip {
                text: "Clear journal"
                enabled: pane.hub.notes.length > 0
                onClicked: pane.hub.notes.slice().forEach(n => n.dismiss())
            }
            Line {
                visible: !pane.hub.notes.length
                text: "No new dispatches"
            }
            Repeater {
                model: pane.hub.notes.slice().reverse()
                Stack {
                    id: notice
                    required property var modelData
                    Heading {
                        text: "✦  " + notice.modelData.appName
                    }
                    Line {
                        text: notice.modelData.summary
                        font.bold: true
                    }
                    Line {
                        text: notice.modelData.body
                    }
                    Flow {
                        width: pane.span
                        spacing: 4
                        Repeater {
                            model: notice.modelData.actions
                            ActionChip {
                                required property var modelData
                                text: modelData.text
                                width: Math.min(implicitWidth, pane.span)
                                onClicked: modelData.invoke()
                            }
                        }
                        ActionChip {
                            text: "Dismiss"
                            onClicked: notice.modelData.dismiss()
                        }
                    }
                }
            }
        }
    }
    Component {
        id: media
        Stack {
            id: music
            property var p: pane.hub.player
            Heading {
                text: music.p?.identity || "No active player"
            }
            Image {
                width: pane.span
                height: Math.min(width, 260)
                source: music.p?.trackArtUrl || ""
                asynchronous: true
                sourceSize.width: 600
                fillMode: Image.PreserveAspectFit
                visible: status === Image.Ready
            }
            Line {
                text: music.p?.trackTitle || ""
                font.bold: true
            }
            Line {
                text: music.p?.trackArtist || ""
            }
            Row {
                spacing: 6
                enabled: !!music.p
                ActionChip {
                    text: "Previous"
                    onClicked: music.p.previous()
                }
                ActionChip {
                    text: music.p?.isPlaying ? "Pause" : "Play"
                    chosen: true
                    onClicked: music.p.togglePlaying()
                }
                ActionChip {
                    text: "Next"
                    onClicked: music.p.next()
                }
            }
        }
    }
    Component {
        id: calendar
        Stack {
            id: cal
            property int offset: 0
            readonly property date month: new Date(pane.hub.now.getFullYear(), pane.hub.now.getMonth() + offset, 1)
            Heading {
                text: Qt.formatDateTime(pane.hub.now, "dddd, d MMMM  ·  HH:mm")
            }
            Row {
                spacing: 6
                ActionChip {
                    text: "‹"
                    onClicked: cal.offset--
                }
                ActionChip {
                    text: Qt.formatDate(cal.month, "MMMM yyyy")
                    onClicked: cal.offset = 0
                }
                ActionChip {
                    text: "›"
                    onClicked: cal.offset++
                }
            }
            Grid {
                columns: 7
                Repeater {
                    model: 49
                    Line {
                        required property int index
                        property date day: new Date(cal.month.getFullYear(), cal.month.getMonth(), index - 6 - (cal.month.getDay() + 6) % 7)
                        width: pane.span / 7
                        height: 38
                        horizontalAlignment: Text.AlignHCenter
                        text: index < 7 ? ["M", "T", "W", "T", "F", "S", "S"][index] : day.getDate()
                        font.bold: index >= 7 && day.toDateString() === pane.hub.now.toDateString()
                        color: index < 7 ? pane.t.gold : font.bold ? pane.t.accent : pane.t.ivory
                        opacity: index < 7 || day.getMonth() === cal.month.getMonth() ? 1 : 0.35
                    }
                }
            }
        }
    }
    Component {
        id: walls
        Stack {
            ActionChip {
                text: "Release background"
                onClicked: pane.hub.change("wallpaper", "")
            }
            Line {
                visible: !pane.d.images.length
                text: "Add PNG, JPEG or WebP files to your wallpaper directory, then reopen this page."
            }
            GridView {
                width: pane.span
                height: Math.max(100, scroll.height - 50)
                clip: true
                cellWidth: width / 2
                cellHeight: 112
                model: pane.d.images
                delegate: Rectangle {
                    id: tile
                    required property string modelData
                    width: pane.span / 2 - 5
                    height: 106
                    color: modelData === pane.pref.wallpaper ? pane.t.gold : pane.t.panel
                    Image {
                        anchors.fill: parent
                        anchors.margins: 3
                        source: tile.modelData
                        sourceSize.width: 340
                        asynchronous: true
                        fillMode: Image.PreserveAspectCrop
                        clip: true
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: pane.hub.change("wallpaper", tile.modelData)
                    }
                }
            }
        }
    }
    Component {
        id: settings
        Stack {
            enabled: pane.hub.ready
            Flow {
                width: pane.span
                spacing: 6
                ActionChip {
                    text: "Widgets"
                    onClicked: pane.hub.show("Widgets", pane.hub.output)
                }
                ActionChip {
                    text: "Switch desktop"
                    onClicked: pane.hub.switcher()
                }
            }
            Heading {
                text: "Region"
            }
            Grid {
                columns: 2
                spacing: 6
                Repeater {
                    model: pane.t.regions
                    ActionChip {
                        required property var modelData
                        required property int index
                        width: (pane.span - 6) / 2
                        text: modelData[1] + "   " + modelData[0]
                        chosen: index === pane.pref.region
                        onClicked: pane.hub.change("region", index)
                    }
                }
            }
            Heading {
                text: "Panel opacity   " + pane.pref.opacity + "%"
            }
            Level {
                from: 70
                value: pane.pref.opacity
                onValueChanged: if (value !== pane.pref.opacity && value >= 70 && !pressed && pane.hub.page === "Settings" && activeFocus)
                    pane.hub.change("opacity", value)
                onPressedChanged: if (!pressed)
                    pane.hub.change("opacity", Math.round(70 + position * 30))
            }
            ActionChip {
                text: "Compact bar"
                chosen: pane.pref.compact
                onClicked: pane.hub.change("compact", !pane.pref.compact)
            }
            ActionChip {
                text: "Panel animations"
                chosen: pane.pref.motion
                onClicked: pane.hub.change("motion", !pane.pref.motion)
            }
        }
    }
    Component {
        id: power
        Stack {
            id: session
            property string pending
            Repeater {
                model: ["Lock", "Suspend", "Logout", "Reboot", "Poweroff"]
                ActionChip {
                    required property string modelData
                    width: pane.span
                    chosen: session.pending === modelData
                    text: chosen ? "Confirm " + modelData : modelData
                    onClicked: {
                        if (modelData === "Lock" || chosen) {
                            pane.hub.send(modelData.toLowerCase());
                            pane.hub.page = "";
                        } else
                            session.pending = modelData;
                    }
                }
            }
            ActionChip {
                visible: !!session.pending
                text: "Cancel"
                onClicked: session.pending = ""
            }
        }
    }
    Component {
        id: widgetsPage
        Stack {
            id: editor
            readonly property var positions: pane.pref.layouts?.[pane.hub.output] || {}
            Heading {
                text: "Desktop  ·  " + pane.hub.output
            }
            Grid {
                columns: 2
                spacing: 6
                Repeater {
                    model: pane.hub.widgetNames
                    ActionChip {
                        required property int index
                        required property string modelData
                        width: (pane.span - 6) / 2
                        text: modelData
                        chosen: editor.positions[modelData]?.enabled ?? (index === 0)
                        onClicked: {
                            const layouts = Object.assign({}, pane.pref.layouts || {});
                            const pos = Object.assign({}, editor.positions[modelData] || {}, {
                                enabled: !chosen
                            });
                            layouts[pane.hub.output] = Object.assign({}, editor.positions, {
                                [modelData]: pos
                            });
                            pane.hub.change("layouts", layouts);
                        }
                    }
                }
            }
            ActionChip {
                text: "Move and resize widgets"
                width: pane.span
                onClicked: {
                    pane.hub.editOutput = pane.hub.output;
                    pane.hub.page = "";
                }
            }
            ActionChip {
                text: "Reset this display"
                onClicked: {
                    const layouts = Object.assign({}, pane.pref.layouts || {});
                    delete layouts[pane.hub.output];
                    pane.hub.change("layouts", layouts);
                }
            }
            Heading {
                text: "Traveler’s notes"
            }
            TextArea {
                id: memo
                width: pane.span
                height: 112
                color: pane.t.ivory
                wrapMode: TextEdit.Wrap
                clip: true
                text: pane.pref.memo || ""
                background: Rectangle {
                    color: pane.t.ink
                    radius: 12
                }
            }
            ActionChip {
                text: "Save note"
                onClicked: pane.hub.change("memo", memo.text)
            }
            Heading {
                text: "Photo"
            }
            Line {
                visible: !pane.d.images.length
                text: "Add images to your wallpaper directory."
            }
            GridView {
                width: pane.span
                height: 180
                clip: true
                cellWidth: width / 3
                cellHeight: 82
                model: pane.d.images
                delegate: Rectangle {
                    id: photo
                    required property string modelData
                    width: pane.span / 3 - 4
                    height: 78
                    color: pane.pref.photo === modelData ? pane.t.gold : pane.t.ink
                    Image {
                        anchors.fill: parent
                        anchors.margins: 3
                        clip: true
                        asynchronous: true
                        sourceSize.width: 240
                        fillMode: Image.PreserveAspectCrop
                        source: photo.modelData
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: pane.hub.change("photo", photo.modelData)
                    }
                }
            }
        }
    }
}
