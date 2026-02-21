// CavaVisualizer.qml - Fully auto-scaling
import QtQuick
import Quickshell
import Quickshell.Io

Rectangle {
    id: root
 
    /* =======================
       Tunables (safe defaults)
       ======================= */
    property real sensitivity: 2.0
    property int minBarHeight: 3
    property color barColor: PywalColors.accent
    property color backgroundColor: PywalColors.background
    property int borderRadius: 8
    property bool showBorder: true
    property bool hideWhenDrawerOpen: true
    property bool drawerIsOpen: false

    /* =======================
       Auto-scaling parameters
       ======================= */
    property int minBars: 12
    property int maxBars: 48
    property int targetBarWidth: 6   // px per bar incl spacing

    /* =======================
       Derived (do not set)
       ======================= */
    readonly property int barCount: {
        if (width <= 0) return minBars
        const count = Math.floor(width / targetBarWidth)
        return Math.max(minBars, Math.min(maxBars, count))
    }

    readonly property int barSpacing: width < 160 ? 1 : 2

    width: implicitWidth
    height: Math.max(26, Math.min(48, width * 0.22))
    color: "transparent"
    clip: true

    implicitWidth: 220

    /* =======================
       Runtime state
       ======================= */
    property list<int> values: Array(barCount).fill(0)
    property bool isRunning: false

    /* =======================
       Background
       ======================= */
    Rectangle {
        anchors.fill: parent
        color: backgroundColor
        radius: borderRadius
    }

    /* =======================
       Restart cava on resize
       ======================= */
    onBarCountChanged: {
        values = Array(barCount).fill(0)
        cavaProc.running = false
        cavaProc.running = true
    }

    /* =======================
       Cava process
       ======================= */
    Process {
        id: cavaProc

        command: [
            "sh", "-c",
            `printf '[general]
framerate=60
bars=${root.barCount}
sleep_timer=3
[output]
channels=mono
method=raw
raw_target=/dev/stdout
data_format=ascii
ascii_max_range=100
[smoothing]
noise_reduction=12
' | cava -p /dev/stdin`
        ]

        stdout: SplitParser {
            onRead: data => {
                root.values = data
                    .slice(0, -1)
                    .split(";")
                    .map(v => parseInt(v, 10))
            }
        }

        onRunningChanged: root.isRunning = running
    }

    /* =======================
       Visualizer bars
       ======================= */
    Row {
        anchors.fill: parent
        anchors.margins: showBorder ? 8 : 4
        spacing: root.barSpacing

        Repeater {
            model: root.barCount

            Rectangle {
                width: Math.max(
                    1,
                    (parent.width - (root.barCount - 1) * root.barSpacing)
                    / root.barCount
                )
                height: parent.height
                color: "transparent"

                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: {
                        const v = root.values[index] || 0
                        const amplified = Math.min(100, v * root.sensitivity)
                        return Math.max(
                            root.minBarHeight,
                            (amplified / 100) * parent.height
                        )
                    }

                    color: root.barColor
                    radius: 2

                    Behavior on height {
                        NumberAnimation {
                            duration: 50
                            easing.type: Easing.OutQuad
                        }
                    }
                }
            }
        }
    }

    /* =======================
       No-audio fallback
       ======================= */
    Text {
        anchors.centerIn: parent
        visible: isRunning && averageLevel() < 5
        text: "♪"
        color: barColor
        opacity: 0.4
        font.pixelSize: height * 0.45
    }

    /* =======================
       Helpers
       ======================= */
    function averageLevel() {
        if (values.length === 0) return 0
        let sum = 0
        for (let i = 0; i < values.length; i++)
            sum += values[i] || 0
        return sum / values.length
    }

    Component.onCompleted: cavaProc.running = true
    Component.onDestruction: cavaProc.running = false
}
