import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Services.Mpris
import Quickshell.Services.Notifications

Scope {
    id: hub
    property TeyvatPalette theme: TeyvatPalette {
        region: hub.settings.region
    }
    property var settings: ({
            region: 0,
            opacity: 94,
            motion: true,
            dnd: false,
            wallpaper: "",
            compact: false
        })
    property var metrics: ({
            volume: -1,
            light: -1,
            images: []
        })
    property bool ready: false
    property string editOutput
    readonly property var widgetNames: ["Clock", "Calendar", "Media", "System", "Notes", "Photo"]
    function switcher() {
        page = "";
        Quickshell.execDetached(["qs", "-p", decodeURIComponent(Qt.resolvedUrl("Switcher.qml").toString().slice(7))]);
    }
    property string page
    property string output
    property string banner
    property string detail
    property var player: Mpris.players.values.find(p => p.isPlaying) || Mpris.players.values[0] || null
    property var apps: DesktopEntries.applications.values
    property var notes: server.trackedNotifications.values
    property date now: clock.date
    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
    function icon(name) {
        return name ? Quickshell.iconPath(name, true) : "";
    }
    function start(name) {
        Quickshell.execDetached([name]);
    }
    function send(k, v) {
        if (bridge.running)
            bridge.write(JSON.stringify([k, v]) + "\n");
        else
            toast("Service offline", "Retrying…");
    }
    function change(k, v) {
        if (!ready)
            return;
        settings = Object.assign({}, settings, {
            [k]: v
        });
        send("save", settings);
    }
    function show(tab, screenName) {
        const name = screenName || Hyprland.focusedMonitor?.name || Quickshell.screens[0]?.name || "";
        page = page === tab && output === name ? "" : tab;
        output = name;
        editOutput = "";
        if (page === "Wallpapers" || page === "Widgets")
            send("gallery");
    }
    function toast(title, body) {
        banner = title;
        detail = body;
        fade.restart();
    }
    function receive(line) {
        try {
            const d = JSON.parse(line);
            if (d.prefs) {
                const p = d.prefs;
                if (!Number.isInteger(p.region) || p.region < 0 || p.region > 7)
                    p.region = 0;
                if (!(p.opacity >= 70 && p.opacity <= 100))
                    p.opacity = 94;
                if (typeof p.wallpaper !== "string" || !p.wallpaper.startsWith("file:///"))
                    p.wallpaper = "";
                settings = Object.assign({}, settings, p);
                ready = true;
            }
            if (d.error)
                toast("Service", d.error);
            else if (metrics.volume >= 0 && (d.volume !== undefined || d.muted !== undefined))
                toast("Sound", (d.muted ?? metrics.muted) ? "Muted" : (d.volume ?? metrics.volume) + "%");
            else if (metrics.light >= 0 && d.light !== undefined)
                toast("Brightness", d.light + "%");
            metrics = Object.assign({}, metrics, d);
        } catch (e) {
            console.error("Bridge", e);
        }
    }
    Timer {
        id: fade
        interval: 3600
        onTriggered: hub.banner = ""
    }
    Process {
        id: bridge
        command: ["python3", "-u", Qt.resolvedUrl("backend.py").toString().replace(/^file:\/\//, "").split("/").map(x => decodeURIComponent(x)).join("/")]
        stdinEnabled: true
        running: true
        stdout: SplitParser {
            onRead: line => hub.receive(line)
        }
        stderr: SplitParser {
            onRead: line => console.warn("Teyvat", line)
        }
        onExited: (code, status) => {
            hub.ready = false;
            console.warn("Bridge stopped", code, status);
            retry.restart();
        }
    }
    Timer {
        id: retry
        interval: 5000
        onTriggered: bridge.running = true
    }
    NotificationServer {
        id: server
        actionsSupported: true
        bodySupported: true
        onNotification: n => {
            n.tracked = true;
            if (!hub.settings.dnd)
                hub.toast(n.summary || n.appName, n.body);
            if (server.trackedNotifications.values.length > 80)
                server.trackedNotifications.values[0].dismiss();
            if (n.expireTimeout > 0 || n.transient)
                lifetime.createObject(n, {
                    interval: n.expireTimeout > 0 ? n.expireTimeout : 5000,
                    note: n
                });
        }
    }
    Component {
        id: lifetime
        Timer {
            required property var note
            running: true
            onTriggered: if (note && note.tracked)
                note.expire()
        }
    }
    IpcHandler {
        target: "teyvat"
        function open(tab: string): void {
            hub.show(tab, "");
        }
        function close(): void {
            hub.page = "";
        }
        function lock(): void {
            hub.page = "";
            hub.send("lock");
        }
    }
}
