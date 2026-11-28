// Punkt desktop clock: the wallpaper's rings become a clock.
//   inner ring  (60 dots)  seconds
//   second ring            minutes, red dot at the current minute
//   third ring             hours of the day (full circle = 24 h)
//   centre                 time, date, weather
// Sits above the wallpaper and below every window; clicks pass through.
// Start/stop: ~/.config/punkt/scripts/desk.sh on|off

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
    id: root

    readonly property color fg: "#ededed"
    readonly property color dim: "#8b8b8b"
    readonly property color faint: "#3a3a3a"
    readonly property color red: "#e0261c"

    property date now: new Date()
    property string temp: ""
    property string cond: ""

    Timer {
        interval: 1000; running: true; repeat: true; triggeredOnStart: true
        onTriggered: root.now = new Date()
    }

    // weather: read the cache at once, then refresh from the network every 15 minutes
    Process {
        id: weather
        property bool refresh: false
        command: [Quickshell.env("HOME") + "/.config/punkt/scripts/weather.sh", refresh ? "refresh" : "read"]
        stdout: SplitParser {
            onRead: line => {
                const p = line.split("|")
                if (p.length >= 2) { root.temp = p[0]; root.cond = p[1] }
            }
        }
    }
    Timer {
        interval: 15 * 60 * 1000; running: true; repeat: true; triggeredOnStart: true
        onTriggered: { weather.refresh = true; weather.running = true }
    }
    Component.onCompleted: weather.running = true

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: win
            required property var modelData
            screen: modelData

            color: "transparent"
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Bottom
            WlrLayershell.namespace: "punkt-desk"
            mask: Region {}

            Canvas {
                id: rings
                anchors.centerIn: parent      // only as big as the rings, not the whole screen
                width: 940
                height: 940

                property int sec: root.now.getSeconds()
                onSecChanged: requestPaint()
                onWidthChanged: requestPaint()
                onHeightChanged: requestPaint()

                function ring(ctx, cx, cy, r, count, frac, size, lit, unlit) {
                    const on = Math.round(count * frac)
                    for (let i = 0; i < count; i++) {
                        const a = (i / count) * 2 * Math.PI - Math.PI / 2
                        ctx.beginPath()
                        ctx.fillStyle = i < on ? lit : unlit
                        ctx.arc(cx + r * Math.cos(a), cy + r * Math.sin(a), i < on ? size : size * 0.8, 0, 2 * Math.PI)
                        ctx.fill()
                    }
                    const a = (on / count) * 2 * Math.PI - Math.PI / 2
                    return Qt.point(cx + r * Math.cos(a), cy + r * Math.sin(a))
                }

                onPaint: {
                    const ctx = getContext("2d")
                    ctx.reset()
                    const cx = width / 2, cy = height / 2
                    const d = root.now
                    const s = d.getSeconds(), m = d.getMinutes(), h = d.getHours()

                    ring(ctx, cx, cy, 450, 180, 0, 2.6, root.fg, "#272727")
                    ring(ctx, cx, cy, 350, 144, (h + m / 60) / 24, 3.2, root.fg, root.faint)
                    const tip = ring(ctx, cx, cy, 250, 120, (m + s / 60) / 60, 3.2, root.fg, root.faint)
                    ring(ctx, cx, cy, 150, 60, (s + 1) / 60, 2.8, root.dim, root.faint)

                    ctx.beginPath()
                    ctx.fillStyle = root.red
                    ctx.arc(tip.x, tip.y, 10, 0, 2 * Math.PI)
                    ctx.fill()
                }
            }

            Column {
                anchors.centerIn: parent
                spacing: 6

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Qt.formatTime(root.now, "HH:mm")
                    color: root.fg
                    font.family: "Doto"
                    font.variableAxes: ({ "wght": 900 })
                    font.pixelSize: 68
                    font.letterSpacing: 2
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Qt.formatDate(root.now, "ddd d MMM").toUpperCase()
                    color: root.dim
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 12
                    font.letterSpacing: 3
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    visible: root.temp !== "" || root.cond !== ""
                    text: (root.temp + "  " + root.cond).trim()
                    color: root.fg
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 12
                    font.letterSpacing: 3
                }
            }
        }
    }
}
