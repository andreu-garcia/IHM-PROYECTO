import QtQuick
import "../theme"
import "../state"

// Mini gráfica de evolución 24h de humedad de suelo (Norte oliva vs Sur carmesí)
Canvas {
    id: spark
    property int ghId: 1
    implicitWidth: 150
    implicitHeight: 24

    onGhIdChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    onPaint: {
        var ctx = getContext("2d")
        ctx.clearRect(0, 0, width, height)
        var series = MockState.buildSeriesData(spark.ghId, "24h")
        if (!series || series.length < 2) return

        function drawLine(key, strokeCol) {
            ctx.beginPath()
            ctx.strokeStyle = strokeCol
            ctx.lineWidth = 1.8
            ctx.lineJoin = "round"
            for (var i = 0; i < series.length; ++i) {
                var px = (i / (series.length - 1)) * (width - 4) + 2
                var py = (height - 2) - (series[i][key] / 100.0) * (height - 4)
                if (i === 0) ctx.moveTo(px, py)
                else ctx.lineTo(px, py)
            }
            ctx.stroke()
        }

        drawLine("humNorte", Theme.ok)
        drawLine("humSur", Theme.crit)
    }
}
