import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.config
import qs.services

PanelWindow {
    id: bar

    required property ShellScreen modelData
    screen: modelData

    anchors.top: true
    implicitWidth: Math.max(Theme.osdWidth, Theme.panelWidth, Theme.barWidth) + Theme.barRadius * 2
    // Tall enough for the largest expansion (control center or notification history)
    implicitHeight: Theme.barHeight + Math.max(Theme.ccMaxHeight, Theme.notifCenterHeight) + Theme.mediaCardInset
        + Theme.barOffset
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: Theme.barHeight + Theme.barOffset
    color: "transparent"

    // The power menu and notification history open on the focused output only
    readonly property bool focusedScreen: Niri.focusedOutput
        ? modelData.name === Niri.focusedOutput : modelData === Quickshell.screens[0]

    // While a panel is open the bar takes the keyboard and moves above the
    // click-to-dismiss backdrop (which sits on the Top layer)
    WlrLayershell.layer: stage.panelOpen ? WlrLayer.Overlay : WlrLayer.Top
    WlrLayershell.keyboardFocus: stage.panelOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    LazyLoader {
        active: stage.panelOpen

        PanelWindow {
            screen: bar.modelData
            anchors { top: true; bottom: true; left: true; right: true; }
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "bar-backdrop"
            WlrLayershell.layer: WlrLayer.Top

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.AllButtons
                onClicked: Panels.close()
            }
        }
    }

    mask: Region { item: stage.notch }

    BackgroundEffect.blurRegion: Theme.barBlur ? blur : null

    // Exactly the painted shape: the notch with its rounded corners, plus the
    // two fillets (a square minus a circle, see Corner.qml) in notch style.
    Region {
        id: blur

        Region {
            item: stage.notch
            topLeftRadius: stage.notch.topLeftRadius
            topRightRadius: stage.notch.topRightRadius
            bottomLeftRadius: stage.notch.bottomLeftRadius
            bottomRightRadius: stage.notch.bottomRightRadius
        }

        Region {
            id: lc
            x: stage.leftCorner.x; y: stage.leftCorner.y
            width: stage.leftCorner.visible ? stage.leftCorner.width : 0
            height: stage.leftCorner.height
            Region {
                shape: RegionShape.Ellipse
                intersection: Intersection.Subtract
                x: lc.x - lc.width; y: lc.y
                width: lc.width * 2; height: lc.height * 2
            }
        }

        Region {
            id: rc
            x: stage.rightCorner.x; y: stage.rightCorner.y
            width: stage.rightCorner.visible ? stage.rightCorner.width : 0
            height: stage.rightCorner.height
            Region {
                shape: RegionShape.Ellipse
                intersection: Intersection.Subtract
                x: rc.x; y: rc.y
                width: rc.width * 2; height: rc.height * 2
            }
        }
    }

    Island {
        id: stage
        anchors.fill: parent
        focusedScreen: bar.focusedScreen
    }
}
