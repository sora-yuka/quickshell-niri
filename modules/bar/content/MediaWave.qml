import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Services.Mpris
import qs.config

// Animated sound wave. Only visible while some MPRIS player is playing.
// Click to pause / resume.
Item {
    id: root

    readonly property var player: {
        const list = Mpris.players.values
        for (let i = 0; i < list.length; i++)
            if (list[i].isPlaying) return list[i]
        return null
    }
    readonly property bool playing: player !== null

    // lo / hi are fractions of waveMaxHeight, ms is the half-cycle length.
    // Different values per bar keep the motion from looking synchronized.
    readonly property var bars: [
        { lo: 0.30, hi: 0.70, ms: 420 },
        { lo: 0.40, hi: 0.90, ms: 560 },
        { lo: 0.25, hi: 1.00, ms: 380 },
        { lo: 0.35, hi: 0.80, ms: 500 }
    ]

    implicitWidth: row.implicitWidth
    implicitHeight: Theme.waveMaxHeight

    opacity: playing ? 1 : 0
    visible: opacity > 0.01
    Behavior on opacity { NumberAnimation { duration: Theme.waveFadeMs; easing.type: Easing.OutCubic } }

    Row {
        id: row
        spacing: Theme.waveBarGap
        height: Theme.waveMaxHeight

        Repeater {
            model: root.bars

            Item {
                id: slot
                required property var modelData
                readonly property real lo: modelData.lo * Theme.waveMaxHeight
                readonly property real hi: modelData.hi * Theme.waveMaxHeight

                width: Theme.waveBarWidth
                height: Theme.waveMaxHeight

                Rectangle {
                    id: bar
                    width: parent.width
                    height: slot.lo
                    radius: width / 2
                    color: Theme.waveColor
                    anchors.verticalCenter: parent.verticalCenter

                    SequentialAnimation on height {
                        running: root.playing
                        loops: Animation.Infinite
                        NumberAnimation { to: slot.hi; duration: slot.modelData.ms; easing.type: Easing.InOutSine }
                        NumberAnimation { to: slot.lo; duration: slot.modelData.ms; easing.type: Easing.InOutSine }
                    }
                }
            }
        }
    }

    // Soft glow behind the bars
    MultiEffect {
        anchors.fill: row
        source: row
        z: -1
        blurEnabled: true
        blurMax: Theme.waveGlowBlur
        blur: 1.0
        opacity: 0.7
    }

    MouseArea {
        anchors { fill: parent; margins: -6; }
        cursorShape: Qt.PointingHandCursor
        onClicked: if (root.player) root.player.togglePlaying()
    }
}
