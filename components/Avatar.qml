import QtQuick
import Quickshell.Widgets
import qs.config
import qs.services

// Round user picture: the configured image, else ~/.face, else an initial.
ClippingRectangle {
    id: root

    property int size: Theme.avatarSize

    implicitWidth: size
    implicitHeight: size
    radius: size / 2
    color: Theme.highlight

    readonly property var candidates: [Config.appearance.avatar, SystemInfo.home + "/.face"].filter(p => p !== "")
    property int attempt: 0
    onCandidatesChanged: attempt = 0

    Text {
        anchors.centerIn: parent
        visible: image.status !== Image.Ready
        text: SystemInfo.user.charAt(0).toUpperCase()
        color: Theme.text
        font { family: Theme.font; pixelSize: root.size * 0.42; weight: 700; }
    }

    Image {
        id: image
        anchors.fill: parent
        source: root.attempt < root.candidates.length ? "file://" + root.candidates[root.attempt] : ""
        fillMode: Image.PreserveAspectCrop
        sourceSize: Qt.size(root.size * 2, root.size * 2)
        asynchronous: true
        onStatusChanged: if (status === Image.Error) root.attempt++
    }
}
