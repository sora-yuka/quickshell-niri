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

    readonly property var candidates: [resolve(Config.appearance.avatar), SystemInfo.home + "/.face"].filter(p => p !== "")
    property int attempt: 0
    onCandidatesChanged: attempt = 0

    // Accept what people paste: quotes, file:// URLs, ~ and $HOME
    function resolve(path) {
        let p = path.trim().replace(/^(["'])(.*)\1$/, "$2")
        if (p.startsWith("file://")) p = decodeURIComponent(p.slice(7))
        if (p === "~" || p.startsWith("~/")) p = SystemInfo.home + p.slice(1)
        else if (p.startsWith("$HOME/")) p = SystemInfo.home + p.slice(5)
        return p
    }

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
        cache: false
        onStatusChanged: if (status === Image.Error) root.attempt++
    }
}
