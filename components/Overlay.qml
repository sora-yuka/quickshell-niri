import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config

// A floating card on the overlay layer with a click-to-dismiss backdrop.
// Children are placed inside the card. Used by the launcher, clipboard,
// settings and power menu.
Scope {
    id: root

    required property string namespace
    property int cardWidth: Theme.searchWidth
    property int cardHeight: 0
    property int radius: Theme.searchRadius
    property bool bordered: true
    property color color: Theme.launcherBackground
    // Distance from the top of the screen; -1 centers the card vertically.
    property int topMargin: -1

    readonly property alias card: card
    default property alias content: card.data

    signal closeRequested()

    PanelWindow {
        anchors { top: true; bottom: true; left: true; right: true; }
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.namespace: root.namespace + "-backdrop"
        WlrLayershell.layer: WlrLayer.Top

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            onClicked: root.closeRequested()
        }
    }

    PanelWindow {
        anchors.top: root.topMargin >= 0
        margins.top: Math.max(root.topMargin, 0)
        implicitWidth: root.cardWidth
        implicitHeight: root.cardHeight

        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.namespace: root.namespace
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        BackgroundEffect.blurRegion: Region { item: card; radius: root.radius; }

        Rectangle {
            id: card
            anchors { top: parent.top; left: parent.left; right: parent.right; }
            height: root.cardHeight
            radius: root.radius
            color: root.color
            border { color: Theme.border; width: root.bordered ? 1 : 0; }
        }
    }
}
