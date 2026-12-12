import QtQuick
import qs.config

SettingRow {
    id: root

    property alias from: slider.from
    property alias to: slider.to
    property alias stepSize: slider.stepSize
    property alias value: slider.value
    // Turns the current value into the label shown next to the slider
    property var format: v => String(Math.round(v))
    signal moved(real value)

    Row {
        spacing: 12

        Slider {
            id: slider
            anchors.verticalCenter: parent.verticalCenter
            onMoved: v => root.moved(v)
        }

        Text {
            width: 48
            anchors.verticalCenter: parent.verticalCenter
            horizontalAlignment: Text.AlignRight
            text: root.format(slider.shownValue)
            color: Theme.textDim
            font { family: Theme.font; pixelSize: Theme.smallFontSize; weight: 500; }
        }
    }
}
