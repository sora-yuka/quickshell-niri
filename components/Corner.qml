import QtQuick
import QtQuick.Shapes
import Quickshell
import qs.config

// Concave fillet joining the notch to the screen edge: a square minus a
// circle centered on its bottom-left (bottom-right when mirrored) corner.
Shape {
    id: root

    property bool mirrored: false
    property color color: Theme.background

    width: Theme.barRadius
    height: Theme.barRadius
    preferredRendererType: Shape.CurveRenderer

    transform: Scale {
        origin.x: root.width / 2
        xScale: root.mirrored ? -1 : 1
    }

    ShapePath {
        fillColor: root.color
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
