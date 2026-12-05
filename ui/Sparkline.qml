import QtQuick 2.15

// Sparkline: short history graph (60 points) for a metric.
// Receives lineColor as property (default: theme accent).
Rectangle {
    id: root

    // Array of real values (e.g. cpuHistory, ramHistory)
    property var points: []
    property color lineColor: "#7aa2f7"
    property int pointCount: 60

    width: 200
    height: 40

    Canvas {
        id: canvas
        anchors.fill: parent
        onPaint: {
            var ctx = canvas.getContext("2d")
            var w = canvas.width
            var h = canvas.height
            var n = root.points.length
            if (n < 2) return

            // Find min/max for scaling
            var min = root.points[0]
            var max = root.points[0]
            for (var i = 1; i < n; i++) {
                if (root.points[i] < min) min = root.points[i]
                if (root.points[i] > max) max = root.points[i]
            }
            var range = max - min
            if (range === 0) range = 1

            ctx.clearRect(0, 0, w, h)
            ctx.strokeStyle = root.lineColor
            ctx.lineWidth = 1.5
            ctx.beginPath()

            for (var i = 0; i < n; i++) {
                var x = (i / Math.max(n - 1, 1)) * w
                var y = h - ((root.points[i] - min) / range) * h
                if (i === 0) ctx.moveTo(x, y)
                else ctx.lineTo(x, y)
            }
            ctx.stroke()
        }
    }
}