import QtQuick
import qs.config
import qs.services

Item {
    id: root

    property color color: Theme.text
    property int bars: 4
    property real barWidth: 3
    property real barSpacing: 2
    property real minHeight: 4

    implicitWidth: bars * barWidth + (bars - 1) * barSpacing
    implicitHeight: Theme.mediaWave

    Row {
        anchors.centerIn: parent
        spacing: root.barSpacing

        Repeater {
            model: root.bars

            Rectangle {
                required property int index

                width: root.barWidth
                radius: width / 2
                anchors.verticalCenter: parent.verticalCenter
                color: root.color
                Behavior on color { ColorAnimation { duration: Theme.colorMs } }

                height: root.minHeight + (root.height - root.minHeight) * (Cava.levels[index] ?? 0)
                Behavior on height { NumberAnimation { duration: Theme.fastMs; easing.type: Easing.OutQuad } }
            }

        }
    }
}
