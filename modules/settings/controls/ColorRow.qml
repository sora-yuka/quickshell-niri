import QtQuick
import QtQuick.Layouts
import qs.config

// Hex color input with a preview swatch, plus a row of presets underneath.
ColumnLayout {
    id: root

    property string label
    property string value
    property var presets: []
    signal picked(string value)

    function valid(hex) { return /^#([0-9a-f]{6}|[0-9a-f]{8})$/i.test(hex) }

    Layout.fillWidth: true
    spacing: 4
    visible: SettingsSearch.matches(label)

    SettingRow {
        label: root.label
        divider: false

        Row {
            spacing: 8

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: Theme.controlHeight
                height: Theme.controlHeight
                radius: Theme.controlRadius
                color: root.value
                border { color: Theme.border; width: 1; }
            }

            TextField {
                implicitWidth: 120
                value: root.value
                placeholder: "#121212"
                onEdited: v => { if (root.valid(v)) root.picked(v) }
            }
        }
    }

    Flow {
        Layout.fillWidth: true
        Layout.bottomMargin: 12
        spacing: 8

        Repeater {
            model: root.presets

            Rectangle {
                required property string modelData
                readonly property bool active: modelData.toLowerCase() === root.value.toLowerCase()

                width: 28
                height: 28
                radius: width / 2
                color: modelData
                border { color: active ? Theme.text : Theme.border; width: active ? 2 : 1; }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.picked(parent.modelData)
                }
            }
        }
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 1
        color: Theme.divider
    }
}
