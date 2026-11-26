import QtQuick
import qs.config
import qs.services

// Current keyboard layout, e.g. "RU  Russian". Click to switch to the next one.
Item {
    id: root

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 10

        RollText {
            color: Theme.text
            text: Niri.layoutCode
            font { pixelSize: Theme.fontSize; family: Theme.fontFamily; weight: 700; }
        }

        RollText {
            color: Theme.textDim
            text: Niri.layoutLanguage
            font { pixelSize: Theme.fontSize; family: Theme.fontFamily; weight: 500; }
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: Niri.nextLayout()
    }
}
