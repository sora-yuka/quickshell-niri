import QtQuick

// Small vector icons: "volume", "volume-low", "muted", "brightness"
Canvas {
    id: root

    property string name: "volume"
    property color color: "#fafafa"

    width: 20
    height: 20

    onNameChanged: requestPaint()
    onColorChanged: requestPaint()
    onWidthChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d")
        ctx.reset()
        ctx.clearRect(0, 0, width, height)
        ctx.scale(width / 24, height / 24)
        ctx.strokeStyle = color
        ctx.fillStyle = color
        ctx.lineWidth = 2
        ctx.lineCap = "round"
        ctx.lineJoin = "round"

        if (name === "brightness") {
            ctx.beginPath()
            ctx.arc(12, 12, 4, 0, Math.PI * 2)
            ctx.fill()
            for (let i = 0; i < 8; i++) {
                const a = i * Math.PI / 4
                ctx.beginPath()
                ctx.moveTo(12 + 7.5 * Math.cos(a), 12 + 7.5 * Math.sin(a))
                ctx.lineTo(12 + 10 * Math.cos(a), 12 + 10 * Math.sin(a))
                ctx.stroke()
            }
            return
        }

        // speaker body
        ctx.beginPath()
        ctx.moveTo(3, 9)
        ctx.lineTo(7, 9)
        ctx.lineTo(12, 5)
        ctx.lineTo(12, 19)
        ctx.lineTo(7, 15)
        ctx.lineTo(3, 15)
        ctx.closePath()
        ctx.fill()

        if (name === "muted") {
            ctx.beginPath()
            ctx.moveTo(16, 9);  ctx.lineTo(22, 15)
            ctx.moveTo(22, 9);  ctx.lineTo(16, 15)
            ctx.stroke()
        } else {
            ctx.beginPath()
            ctx.arc(12, 12, 5, -0.9, 0.9, false)
            ctx.stroke()
            if (name === "volume") {
                ctx.beginPath()
                ctx.arc(12, 12, 9, -0.9, 0.9, false)
                ctx.stroke()
            }
        }
    }
}
