import QtQuick
import qs.config

// Segmented control. `options` is a list of { value, label }.
SettingRow {
    id: root

    property var options: []
    property string value
    signal selected(string value)

    Rectangle {
        implicitWidth: segments.implicitWidth + 6
        implicitHeight: Theme.controlHeight
        radius: Theme.controlRadius
        color: Theme.surface

        Row {
            id: segments
            anchors.centerIn: parent

            Repeater {
                model: root.options

                Rectangle {
                    required property var modelData
                    readonly property bool active: modelData.value === root.value

                    width: Math.max(72, label.implicitWidth + 24)
                    height: Theme.controlHeight - 6
                    radius: Theme.controlRadius - 2
                    color: active ? Theme.highlight : "transparent"
                    Behavior on color { ColorAnimation { duration: Theme.fadeMs } }

                    Text {
                        id: label
                        anchors.centerIn: parent
                        text: parent.modelData.label
                        color: parent.active ? Theme.text : Theme.textDim
                        font { family: Theme.font; pixelSize: Theme.fontSize; weight: 500; }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.selected(parent.modelData.value)
                    }
                }
            }
        }
    }
}
