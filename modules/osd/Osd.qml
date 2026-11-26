import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pipewire
import qs.config

// Pop-up indicator for volume and screen brightness.
// Volume comes from PipeWire (any way of changing it triggers the OSD),
// brightness is read from /sys/class/backlight.
Scope {
    id: root

    property bool shown: false
    property string kind: "volume"     // "volume" | "brightness"
    property real value: 0             // 0..1 (volume may exceed 1)
    property bool muted: false

    property bool armed: false         // ignore the initial values at startup

    function show(k, v, m) {
        if (!armed) return
        kind = k
        value = v
        muted = m
        shown = true
        hideTimer.restart()
    }

    Timer { id: armTimer; interval: 1000; running: true; onTriggered: root.armed = true }
    Timer { id: hideTimer; interval: Theme.osdHoldMs; onTriggered: root.shown = false }

    // ---- volume ------------------------------------------------------------

    PwObjectTracker { objects: [Pipewire.defaultAudioSink] }

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var audio: sink ? sink.audio : null

    // A new output device reports its volume: don't pop up for that
    onSinkChanged: { armed = false; armTimer.restart() }

    Connections {
        target: root.audio
        ignoreUnknownSignals: true
        function onVolumeChanged() { root.show("volume", root.audio.volume, root.audio.muted) }
        function onMutedChanged()  { root.show("volume", root.audio.volume, root.audio.muted) }
    }

    // ---- brightness --------------------------------------------------------

    property real lastBrightness: -1

    Process {
        id: blQuery
        command: ["sh", "-c",
            "for d in /sys/class/backlight/*; do echo $(cat $d/brightness) $(cat $d/max_brightness); break; done"]
        stdout: StdioCollector {
            onStreamFinished: {
                const p = text.trim().split(" ")
                if (p.length < 2) return
                const max = parseFloat(p[1])
                if (!(max > 0)) return
                const v = parseFloat(p[0]) / max
                if (root.lastBrightness >= 0 && Math.abs(v - root.lastBrightness) > 0.001)
                    root.show("brightness", v, false)
                root.lastBrightness = v
            }
        }
    }

    Timer {
        interval: 250
        running: true
        repeat: true
        onTriggered: if (!blQuery.running) blQuery.running = true
    }

    // ---- window ------------------------------------------------------------

    PanelWindow {
        id: win

        // 0 -> 1 while the OSD is showing
        property real p: root.shown ? 1 : 0
        Behavior on p { NumberAnimation { duration: Theme.osdFadeMs; easing.type: Easing.OutCubic } }

        visible: p > 0.01
        color: "transparent"
        mask: Region {}                       // click-through
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "qs-osd"

        anchors { bottom: true }
        margins { bottom: Theme.osdBottomMargin }
        implicitWidth: Theme.osdHeight + 10 + Theme.osdCapsuleWidth + 40
        implicitHeight: Theme.osdHeight + 40

        Row {
            id: card
            anchors.centerIn: parent
            spacing: 10

            opacity: win.p
            scale: 0.92 + 0.08 * win.p
            transform: Translate { y: (1 - win.p) * 14 }

            // Round badge with the icon
            Rectangle {
                width: Theme.osdHeight
                height: Theme.osdHeight
                radius: width / 2
                color: Theme.bg
                border { width: 1; color: Theme.snowGhost }

                Icon {
                    anchors.centerIn: parent
                    width: 20; height: 20
                    color: Theme.snow
                    name: root.kind === "brightness" ? "brightness"
                        : (root.muted || root.value <= 0.001) ? "muted"
                        : root.value < 0.34 ? "volume-low" : "volume"
                }
            }

            // Capsule with the slider and the percentage
            Rectangle {
                width: Theme.osdCapsuleWidth
                height: Theme.osdHeight
                radius: height / 2
                color: Theme.bg
                border { width: 1; color: Theme.snowGhost }

                Rectangle {
                    id: track
                    anchors {
                        left: parent.left; leftMargin: 20
                        right: label.left; rightMargin: 12
                        verticalCenter: parent.verticalCenter
                    }
                    height: Theme.osdTrackHeight
                    radius: height / 2
                    color: Theme.snowFaint

                    Rectangle {
                        height: parent.height
                        radius: height / 2
                        color: root.muted ? Theme.snowSoft : Theme.snow
                        width: parent.width * Math.max(0, Math.min(1, root.muted ? 0 : root.value))
                        Behavior on width { NumberAnimation { duration: 110; easing.type: Easing.OutCubic } }
                    }
                }

                Text {
                    id: label
                    anchors { right: parent.right; rightMargin: 20; verticalCenter: parent.verticalCenter; }
                    width: 40
                    horizontalAlignment: Text.AlignRight
                    color: Theme.text
                    text: root.muted ? "Mute" : Math.round(root.value * 100) + "%"
                    font { pixelSize: 13; family: Theme.fontFamily; weight: 600; }
                }
            }
        }
    }
}
