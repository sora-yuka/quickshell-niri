import QtQuick
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Mpris
import qs.config

// Floating pill: album art, track title, animated sound wave.
// Only visible while an MPRIS player is playing. Click to pause / resume.
Item {
    id: root

    readonly property var player: {
        const list = Mpris.players.values
        for (let i = 0; i < list.length; i++)
            if (list[i].isPlaying) return list[i]
        return null
    }
    readonly property bool playing: player !== null

    // Keep showing the last player while fading out
    property var lastPlayer: null
    onPlayerChanged: if (player) lastPlayer = player
    readonly property var shownPlayer: player ? player : lastPlayer

    readonly property string title: shownPlayer && shownPlayer.trackTitle
        ? shownPlayer.trackTitle : "Playing"
    readonly property string art: shownPlayer && shownPlayer.trackArtUrl
        ? shownPlayer.trackArtUrl : ""

    readonly property var bars: [
        { lo: 0.30, hi: 0.70, ms: 420 },
        { lo: 0.40, hi: 0.90, ms: 560 },
        { lo: 0.25, hi: 1.00, ms: 380 },
        { lo: 0.35, hi: 0.80, ms: 500 }
    ]

    implicitWidth: pill.width
    implicitHeight: Theme.mediaHeight

    opacity: playing ? 1 : 0
    scale: playing ? 1 : 0.9
    visible: opacity > 0.01
    transformOrigin: Item.Right
    Behavior on opacity { NumberAnimation { duration: Theme.mediaFadeMs; easing.type: Easing.OutCubic } }
    Behavior on scale   { NumberAnimation { duration: Theme.mediaFadeMs; easing.type: Easing.OutCubic } }

    Rectangle {
        id: pill
        height: Theme.mediaHeight
        width: row.implicitWidth + 4 + 14
        radius: height / 2
        color: Theme.bg
        border { width: 1; color: Theme.snowGhost }

        Behavior on width { NumberAnimation { duration: Theme.pillWidthMs; easing.type: Easing.OutCubic } }

        Row {
            id: row
            anchors { left: parent.left; leftMargin: 4; verticalCenter: parent.verticalCenter; }
            spacing: 10

            // Album art
            ClippingRectangle {
                width: Theme.mediaHeight - 8
                height: width
                radius: 7
                color: Theme.snowFaint
                anchors.verticalCenter: parent.verticalCenter

                Image {
                    anchors.fill: parent
                    source: root.art
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    visible: status === Image.Ready
                }
            }

            // Title
            RollText {
                anchors.verticalCenter: parent.verticalCenter
                text: root.title
                maximumWidth: Theme.mediaTitleMax
                color: Theme.text
                font { pixelSize: 13; family: Theme.fontFamily; weight: 600; }
            }

            // Sound wave
            Row {
                anchors.verticalCenter: parent.verticalCenter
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
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: if (root.player) root.player.togglePlaying()
    }
}
