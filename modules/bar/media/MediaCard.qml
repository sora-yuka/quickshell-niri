import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell.Widgets
import qs.config
import qs.services

Item {
    id: root

    property bool active: false
    property color accent: Theme.text

    readonly property var player: Media.active
    readonly property real liveLength: (player?.lengthSupported ?? false) ? player.length : 0
    property real lastLength: 0
    readonly property real trackLength: liveLength > 0 ? liveLength : lastLength

    onLiveLengthChanged: if (liveLength > 0) lastLength = liveLength
    onPlayerChanged: lastLength = liveLength

    readonly property bool canSeek: (player?.canSeek ?? false) && trackLength > 0

    readonly property real shownPosition: bar.dragging ? bar.dragFraction * trackLength
                                                       : Math.min(player?.position ?? 0, trackLength)
    readonly property real fraction: trackLength > 0 ? Math.max(0, Math.min(1, shownPosition / trackLength)) : 0

    function seekBy(seconds) {
        if (!root.canSeek)
            return;
        root.player.seek(seconds);
        Qt.callLater(() => root.player?.positionChanged());
    }

    function format(sec) {
        sec = Math.max(0, Math.floor(sec));
        const h = Math.floor(sec / 3600);
        const m = Math.floor((sec % 3600) / 60);
        const s = sec % 60;
        const mm = (h > 0 && m < 10 ? "0" : "") + m;
        const ss = (s < 10 ? "0" : "") + s;
        return h > 0 ? `${h}:${mm}:${ss}` : `${mm}:${ss}`;
    }

    Timer {
        interval: 250
        repeat: true
        running: root.active && (root.player?.isPlaying ?? false)
        triggeredOnStart: true
        onTriggered: root.player?.positionChanged()
    }

    onActiveChanged: if (active) player?.positionChanged()

    Rectangle {
        anchors.fill: parent
        radius: Theme.mediaCardRadius
        color: Theme.surface
    }

    ClippingRectangle {
        anchors.fill: parent
        color: "transparent"
        radius: Theme.mediaCardRadius

        opacity: bgArt.status === Image.Ready ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.resizeMs } }

        Image {
            id: bgArt
            anchors.fill: parent
            visible: false
            source: Media.artUrl
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            sourceSize: Qt.size(96, 96)
        }

        MultiEffect {
            anchors.fill: parent
            source: bgArt
            autoPaddingEnabled: false
            scale: 1.5
            blurEnabled: true
            blur: 1.0
            blurMax: 64
            saturation: 0.4
        }

        Rectangle {
            anchors.fill: parent
            color: Theme.scrim
        }
    }

    ColumnLayout {
        anchors {
            fill: parent
            leftMargin: Theme.mediaCardPad
            rightMargin: Theme.mediaCardPad
            topMargin: 14
            bottomMargin: 12
        }

        spacing: 4
        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            ClippingRectangle {
                implicitWidth: Theme.mediaCardArt
                implicitHeight: Theme.mediaCardArt
                radius: 10
                color: Theme.surface

                Text {
                    anchors.centerIn: parent
                    visible: art.status !== Image.Ready
                    text: "\uf001"
                    color: Theme.textDim
                    font { family: Theme.iconFont; pixelSize: 18 }
                }

                Image {
                    id: art
                    anchors.fill: parent
                    source: Media.artUrl
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    sourceSize: Qt.size(160, 160)
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                Text {
                    Layout.fillWidth: true
                    text: root.player?.trackTitle ?? ""
                    elide: Text.ElideRight
                    color: Theme.text
                    font { family: Theme.font; pixelSize: Theme.titleFontSize; weight: 700 }
                }

                Text {
                    Layout.fillWidth: true
                    text: root.player?.trackArtist ?? ""
                    elide: Text.ElideRight
                    color: Theme.textDim
                    font { family: Theme.font; pixelSize: Theme.fontSize; weight: 500 }
                }
            }
        }

        Item { Layout.fillHeight: true }

        // --- Progress bar ("road") ------------------------------------------
        Item {
            id: bar
            Layout.fillWidth: true
            implicitHeight: 14

            property bool dragging: false
            property real dragFraction: 0

            Rectangle {
                id: track
                anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter }
                height: Theme.mediaCardTrack
                radius: height / 2
                color: Theme.osdBackground

                Rectangle {
                    height: parent.height
                    radius: parent.radius
                    width: parent.width * root.fraction
                    color: root.accent
                    Behavior on color { ColorAnimation { duration: Theme.colorMs } }
                }
            }

            MouseArea {
                anchors.fill: parent
                enabled: root.canSeek
                cursorShape: Qt.PointingHandCursor

                function fractionAt(x) { return Math.max(0, Math.min(1, x / width)); }

                onPressed: m => { bar.dragFraction = fractionAt(m.x); bar.dragging = true; }
                onPositionChanged: m => { if (pressed) bar.dragFraction = fractionAt(m.x); }
                onReleased: m => {
                    root.player.position = fractionAt(m.x) * root.trackLength;
                    bar.dragging = false;
                }
                onCanceled: bar.dragging = false
            }
        }

        // --- Times --------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true

            Text {
                text: root.format(root.shownPosition)
                color: Theme.textDim
                font { family: Theme.font; pixelSize: Theme.smallFontSize; weight: 500 }
            }

            Item { Layout.fillWidth: true }

            Text {
                text: "-" + root.format(root.trackLength - root.shownPosition)
                color: Theme.textDim
                font { family: Theme.font; pixelSize: Theme.smallFontSize; weight: 500 }
            }
        }

        // --- Controls -----------------------------------------------------
        Item {
            Layout.fillWidth: true
            implicitHeight: 36

            Row {
                anchors.centerIn: parent
                spacing: 14

                MediaButton {
                    anchors.verticalCenter: parent.verticalCenter
                    glyph: "\uf048"
                    iconSize: 14
                    enabled: root.player?.canGoPrevious ?? false
                    onClicked: root.player.previous()
                }

                MediaButton {
                    anchors.verticalCenter: parent.verticalCenter
                    filled: true
                    glyph: (root.player?.isPlaying ?? false) ? "\uf04c" : "\uf04b"
                    iconSize: 14
                    enabled: root.player?.canTogglePlaying ?? false
                    onClicked: root.player.togglePlaying()
                }

                MediaButton {
                    anchors.verticalCenter: parent.verticalCenter
                    glyph: "\uf051"
                    iconSize: 14
                    enabled: root.player?.canGoNext ?? false
                    onClicked: root.player.next()
                }
            }

            Row {
                anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                spacing: 4

                MediaButton {
                    glyph: "\uf0e2"                 // rotate left
                    badge: String(Theme.mediaSeekStep)
                    iconSize: 20
                    enabled: root.canSeek
                    onClicked: root.seekBy(-Theme.mediaSeekStep)
                }

                MediaButton {
                    glyph: "\uf01e"                 // rotate right
                    badge: String(Theme.mediaSeekStep)
                    iconSize: 20
                    enabled: root.canSeek
                    onClicked: root.seekBy(Theme.mediaSeekStep)
                }
            }
        }
    }
}
