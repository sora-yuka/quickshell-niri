import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import qs.config
import qs.services

RowLayout {
    spacing: Theme.barSpacing

    Text {
        Layout.preferredWidth: 16
        horizontalAlignment: Text.AlignHCenter
        color: Audio.muted ? Theme.textDim : Theme.text
        font { family: Theme.iconFont; pixelSize: 16 }

        text: {
            const cp = (Audio.muted || Audio.volume <= 0) ? 0xf075f
                     : Audio.volume < 0.34 ? 0xf057f
                     : Audio.volume < 0.67 ? 0xf0580
                     : 0xf057e;
            return String.fromCodePoint(cp);
        }
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 4
        radius: 2
        color: Theme.osdBackground

        Rectangle {
            height: parent.height
            radius: parent.radius
            color: Audio.muted ? Theme.textDim : Theme.osdHighlight
            width: parent.width * Math.min(Audio.volume, 1)
            Behavior on width { NumberAnimation { duration: Theme.fastMs; easing.type: Easing.OutCubic } }
        }
    }

    Text {
        Layout.preferredWidth: 24
        horizontalAlignment: Text.AlignRight
        text: Math.round(Audio.volume * 100)
        color: Theme.text
        font { family: Theme.font; pixelSize: Theme.fontSize; weight: 600 }
    }
}
