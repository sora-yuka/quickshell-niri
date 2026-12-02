import Quickshell
import QtQuick
import qs.config
import qs.modules.bar.clock

PanelWindow {
    id: bar

    required property ShellScreen modelData
    screen: modelData

    anchors.top: true
    implicitWidth: Math.max(Theme.osdWidth, Theme.mediaNotchWidth) + Theme.barRadius * 2
    implicitHeight: Theme.mediaNotchHeight
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: Theme.barHeight
    color: "transparent"

    mask: Region { item: stage.notch }

    CenterStage {
        id: stage
        anchors.fill: parent
    }
}
