import QtQuick
import QtQuick.Layouts
import qs.config

// Label + optional description on the left, a control on the right, a
// hairline underneath. Hidden while it doesn't match the sidebar search.
Item {
    id: root

    property string label
    property string description: ""
    property bool divider: true
    default property alias control: slot.data

    Layout.fillWidth: true
    implicitHeight: Math.max(texts.implicitHeight, slot.childrenRect.height) + 24
    visible: SettingsSearch.matches(label, description)

    ColumnLayout {
        id: texts
        anchors { left: parent.left; right: slot.left; rightMargin: 24; verticalCenter: parent.verticalCenter; }
        spacing: 2

        Text {
            Layout.fillWidth: true
            text: root.label
            color: Theme.text
            elide: Text.ElideRight
            font { family: Theme.font; pixelSize: Theme.fontSize; weight: 500; }
        }

        Text {
            Layout.fillWidth: true
            visible: root.description !== ""
            text: root.description
            color: Theme.textFaint
            wrapMode: Text.WordWrap
            font { family: Theme.font; pixelSize: Theme.smallFontSize; }
        }
    }

    Item {
        id: slot
        anchors { right: parent.right; verticalCenter: parent.verticalCenter; }
        width: childrenRect.width
        height: childrenRect.height
    }

    Rectangle {
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; }
        height: 1
        visible: root.divider
        color: Theme.divider
    }
}
