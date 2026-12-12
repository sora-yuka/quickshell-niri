import QtQuick
import QtQuick.Layouts
import qs.config
import qs.modules.bar.media
import qs.services

// Shown inside the notch on hover: the media card (when something is
// playing), network / bluetooth / battery tiles, volume and brightness, then
// the notification history.
Item {
    id: root

    property bool active: false
    property color accent: Theme.text
    // False shows only the media card
    property bool showControls: true

    implicitHeight: col.implicitHeight

    ColumnLayout {
        id: col
        anchors { top: parent.top; left: parent.left; right: parent.right; }
        spacing: Theme.ccSpacing

        MediaCard {
            Layout.fillWidth: true
            Layout.preferredHeight: Theme.mediaCardHeight
            Layout.bottomMargin: root.showControls ? Theme.ccSpacing / 2 : 0
            visible: Config.bar.showMedia && Media.available
            active: root.active && visible
            accent: root.accent
        }

        RowLayout {
            Layout.fillWidth: true
            visible: root.showControls
            spacing: Theme.ccSpacing

            Tile {
                glyph: Wifi.glyph
                title: Wifi.label
                status: Wifi.status
                on: Wifi.enabled || Wifi.wired
                clickable: Wifi.hasWifi
                onClicked: Wifi.toggle()
            }

            Tile {
                glyph: Bluez.glyph
                title: "Bluetooth"
                status: Bluez.status
                on: Bluez.enabled
                clickable: Bluez.available
                onClicked: Bluez.toggle()
            }

            Tile {
                visible: Battery.available
                glyph: Battery.glyph
                title: Battery.percent
                status: Battery.status
                on: Battery.charging || Battery.full
                clickable: false
            }
        }

        SliderRow {
            glyph: String.fromCodePoint((Audio.muted || Audio.volume <= 0) ? 0xf075f
                 : Audio.volume < 0.34 ? 0xf057f
                 : Audio.volume < 0.67 ? 0xf0580 : 0xf057e)
            visible: root.showControls
            value: Math.min(Audio.volume, 1)
            dimmed: Audio.muted
            enabled: Audio.sink !== null
            onGlyphClicked: Audio.sink.audio.muted = !Audio.muted
            onMoved: v => {
                Audio.sink.audio.volume = v
                if (Audio.muted && v > 0) Audio.sink.audio.muted = false
            }
        }

        SliderRow {
            visible: root.showControls && Brightness.available
            glyph: String.fromCodePoint(Brightness.value < 0.34 ? 0xf00de
                 : Brightness.value < 0.67 ? 0xf00df : 0xf00e0)
            value: Brightness.value
            onMoved: v => Brightness.set(v)
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.topMargin: Theme.ccSpacing / 2
            implicitHeight: 1
            visible: root.showControls
            color: Theme.divider
        }

        NotificationCenter {
            Layout.fillWidth: true
            visible: root.showControls
            maxHeight: Theme.ccNotifHeight
            emptyHeight: 40
        }
    }

    // Toggle tile: round icon, title and a status line.
    component Tile: Rectangle {
        id: tile

        property string glyph
        property string title
        property string status
        property bool on: false
        property bool clickable: true
        signal clicked()

        Layout.fillWidth: true
        Layout.preferredWidth: 1
        implicitHeight: Theme.ccTileHeight
        radius: Theme.ccTileRadius
        color: tileMouse.containsMouse && clickable ? Theme.highlight : on ? Theme.ccTileOn : Theme.surface
        Behavior on color { ColorAnimation { duration: Theme.fadeMs } }

        RowLayout {
            anchors { fill: parent; leftMargin: 10; rightMargin: 12; }
            spacing: 10

            Rectangle {
                implicitWidth: 36
                implicitHeight: 36
                radius: width / 2
                color: tile.on ? Theme.text : Theme.surface
                Behavior on color { ColorAnimation { duration: Theme.fadeMs } }

                Text {
                    anchors.centerIn: parent
                    text: tile.glyph
                    color: tile.on ? Theme.background : Theme.textDim
                    font { family: Theme.iconFont; pixelSize: 17; }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                Text {
                    Layout.fillWidth: true
                    text: tile.title
                    elide: Text.ElideRight
                    color: Theme.text
                    font { family: Theme.font; pixelSize: Theme.fontSize; weight: 600; }
                }

                Text {
                    Layout.fillWidth: true
                    text: tile.status
                    elide: Text.ElideRight
                    color: Theme.textDim
                    font { family: Theme.font; pixelSize: Theme.smallFontSize; }
                }
            }
        }

        MouseArea {
            id: tileMouse
            anchors.fill: parent
            hoverEnabled: true
            enabled: tile.clickable
            cursorShape: Qt.PointingHandCursor
            onClicked: tile.clicked()
        }
    }

    // Icon (click to act, e.g. mute), draggable track, percentage.
    component SliderRow: RowLayout {
        id: slider

        property string glyph
        property real value: 0
        property bool dimmed: false
        signal moved(real value)
        signal glyphClicked()

        readonly property real shown: drag.pressed ? drag.fraction : value

        Layout.fillWidth: true
        implicitHeight: Theme.ccSliderRow
        spacing: 12
        opacity: enabled ? 1 : 0.4

        Text {
            Layout.preferredWidth: 22
            horizontalAlignment: Text.AlignHCenter
            text: slider.glyph
            color: slider.dimmed ? Theme.textFaint : Theme.text
            font { family: Theme.iconFont; pixelSize: 17; }

            MouseArea {
                anchors { fill: parent; margins: -6; }
                cursorShape: Qt.PointingHandCursor
                onClicked: slider.glyphClicked()
            }
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            Rectangle {
                id: track
                anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter; }
                height: 6
                radius: height / 2
                color: Theme.osdBackground

                Rectangle {
                    height: parent.height
                    radius: parent.radius
                    width: parent.width * slider.shown
                    color: slider.dimmed ? Theme.textFaint : Theme.osdHighlight
                    Behavior on width {
                        enabled: !drag.pressed
                        NumberAnimation { duration: Theme.fastMs; easing.type: Easing.OutCubic }
                    }
                }
            }

            Rectangle {
                width: 14
                height: 14
                radius: width / 2
                anchors.verticalCenter: parent.verticalCenter
                x: slider.shown * (parent.width - width)
                color: Theme.text
                opacity: drag.containsMouse || drag.pressed ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: Theme.fadeMs } }
            }

            MouseArea {
                id: drag

                property real fraction: 0

                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor

                function update(x) {
                    fraction = Math.max(0, Math.min(1, x / width))
                    slider.moved(fraction)
                }

                onPressed: m => update(m.x)
                onPositionChanged: m => { if (pressed) update(m.x) }
            }
        }

        Text {
            Layout.preferredWidth: 38
            horizontalAlignment: Text.AlignRight
            text: Math.round(slider.shown * 100) + "%"
            color: Theme.textDim
            font { family: Theme.font; pixelSize: Theme.smallFontSize; weight: 600; }
        }
    }
}
