import QtQuick
import Quickshell
import qs.config

Item {
    id: root

    property string timeFormat: "hh:mm"
    property string dateFormat: "ddd d"

    implicitHeight: row.implicitHeight
    implicitWidth: row.implicitWidth

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: Theme.barSpacing

        Text {
            color: Theme.text
            text: Qt.formatDateTime(clock.date, root.timeFormat)
            font {
                family: Theme.font
                pixelSize: Theme.fontSize
                weight: 600
            }
        }

        Text {
            color: Theme.textDim
            text: Qt.formatDateTime(clock.date, root.dateFormat)
            font {
                family: Theme.font
                pixelSize: Theme.fontSize
                weight: 500
            }
        }
    }
}
