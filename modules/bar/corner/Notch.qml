import QtQuick
import QtQuick.Shapes
import Quickshell
import qs.config

Shape {
    id: root

    property bool mirrored: false

    width: Theme.barRadius
    height: Theme.barRadius
    preferredRendererType: Shape.CurveRenderer

    transform: Scale {
        origin.x: root.width / 2
        xScale: root.mirrored ? -1 : 1
    }

    ShapePath {
        fillColor: Theme.background
        strokeColor: "transparent"

        startX: 0; startY: 0
        PathLine { x: root.width; y: 0 }
        PathLine { x: root.width; y: root.height }
        PathArc {
            x: 0; y: 0
            radiusX: root.width; radiusY: root.height
            direction: PathArc.Counterclockwise
        }
    }
}
