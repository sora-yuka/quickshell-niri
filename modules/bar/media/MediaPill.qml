import QtQuick
import Quickshell.Widgets
import qs.config
import qs.services

ClippingRectangle {
    id: root

    property color dominant: Theme.text

    implicitWidth: Theme.mediaSize
    implicitHeight: Theme.mediaSize
    radius: Theme.mediaRadius
    color: Theme.snowGhost

    Text {
        anchors.centerIn: parent
        visible: art.status !== Image.Ready
        text: "\uf001"
        color: Theme.textDim
        font { family: Theme.iconFont; pixelSize: 12 }
    }

    Image {
        id: art
        anchors.fill: parent
        source: Media.artUrl
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        sourceSize: Qt.size(64, 64)
    }

    Canvas {
        id: sampler
        width: 24
        height: 24
        opacity: 0
        renderTarget: Canvas.Image

        property string source: Media.artUrl
        property string loadedSource: ""

        function load() {
            if (loadedSource !== "") {
                unloadImage(loadedSource);
                loadedSource = "";
            }
            if (source === "") {
                root.dominant = Theme.text;
                return;
            }
            loadImage(source);
            loadedSource = source;
        }

        onSourceChanged: load()
        Component.onCompleted: load()
        onImageLoaded: requestPaint()

        onPaint: {
            if (loadedSource === "" || !isImageLoaded(loadedSource))
                return;
            const ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            ctx.drawImage(loadedSource, 0, 0, width, height);
            const px = ctx.getImageData(0, 0, width, height).data;

            let r = 0, g = 0, b = 0, wSum = 0;
            for (let i = 0; i < px.length; i += 4) {
                const pr = px[i] / 255, pg = px[i + 1] / 255, pb = px[i + 2] / 255;
                const mx = Math.max(pr, pg, pb), mn = Math.min(pr, pg, pb);
                if (mx < 0.12) continue;
                const sat = (mx - mn) / mx;
                const w = 0.05 + sat * sat;
                r += pr * w; g += pg * w; b += pb * w; wSum += w;
            }
            if (wSum === 0) {
                root.dominant = Theme.text;
                return;
            }

            const c = Qt.rgba(r / wSum, g / wSum, b / wSum, 1);
            const s = c.hslSaturation < 0.12 ? c.hslSaturation
                                            : Math.max(c.hslSaturation, 0.5);
            const l = Math.min(Math.max(c.hslLightness, 0.6), 0.78);
            root.dominant = Qt.hsla(c.hslHue, s, l, 1);
        }
    }
}

