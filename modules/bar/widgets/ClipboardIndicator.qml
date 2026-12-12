import QtQuick
import qs.config
import qs.services

// "Copied  <preview>". Click to open the clipboard history.
Item {
    id: root

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    Row {
        id: row
        anchors.centerIn: parent
        spacing: Theme.barSpacing

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Clipboard.isImage ? "" : ""
            color: Theme.text
            font { family: Theme.iconFont; pixelSize: Theme.fontSize; }
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: "Copied"
            color: Theme.text
            font { family: Theme.font; pixelSize: Theme.fontSize; weight: 600; }
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, Theme.clipPreviewWidth)
            visible: text !== ""
            text: Clipboard.preview
            elide: Text.ElideRight
            textFormat: Text.PlainText
            color: Theme.textDim
            font { family: Theme.font; pixelSize: Theme.fontSize; weight: 500; }
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: Panels.open("clipboard")
    }
}
