import QtQuick

Canvas {
    id: root
    property var points: []
    property color lineColor: "#7aa2f7"

    onPointsChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    onLineColorChanged: requestPaint()

    onPaint: {
        var ctx = getContext("2d")
        ctx.clearRect(0, 0, width, height)
        var values = root.points || []
        if (values.length < 2 || width <= 0 || height <= 0) return

        var max = 0
        for (var i = 0; i < values.length; i++)
            max = Math.max(max, Number(values[i]) || 0)
        if (max <= 0) max = 1

        ctx.beginPath()
        ctx.lineWidth = 1.6
        ctx.strokeStyle = root.lineColor
        for (var j = 0; j < values.length; j++) {
            var x = j / (values.length - 1) * width
            var y = height - 2 - ((Number(values[j]) || 0) / max) * (height - 4)
            if (j === 0) ctx.moveTo(x, y)
            else ctx.lineTo(x, y)
        }
        ctx.stroke()
    }
}
