import QtQuick
import "../theme"
import "../state"

// Gráfica interactiva multi-variable en Canvas (doble eje: Humedad/Tª izquierda, Radiación derecha)
Rectangle {
    id: chartBox
    property int ghId: 1
    property string rangeKey: "24h"
    property bool showHumNorte: true
    property bool showHumSur: true
    property bool showRadiacion: true
    property bool showTempInt: true
    property bool showTempExt: false

    readonly property var series: MockState.buildSeriesData(ghId, rangeKey)
    property int hoverIndex: -1

    color: Theme.surface
    border.color: Theme.border
    border.width: 1
    radius: Theme.radiusSm
    clip: true

    onGhIdChanged: { hoverIndex = -1; plotCanvas.requestPaint() }
    onRangeKeyChanged: { hoverIndex = -1; plotCanvas.requestPaint() }
    onShowHumNorteChanged: plotCanvas.requestPaint()
    onShowHumSurChanged: plotCanvas.requestPaint()
    onShowRadiacionChanged: plotCanvas.requestPaint()
    onShowTempIntChanged: plotCanvas.requestPaint()
    onShowTempExtChanged: plotCanvas.requestPaint()
    onHoverIndexChanged: plotCanvas.requestPaint()

    // Estado vacío cuando no hay datos en el intervalo
    Column {
        visible: chartBox.series.length === 0
        anchors.centerIn: parent
        spacing: 6

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Sin datos registrados en este intervalo"
            font.family: Theme.fontFamily
            font.pixelSize: 16
            font.bold: true
            color: Theme.text
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Seleccione «Últimas 24 h» o «Últimos 7 días» para consultar las series."
            font.family: Theme.fontFamily
            font.pixelSize: 13
            color: Theme.textMuted
        }
    }

    Canvas {
        id: plotCanvas
        visible: chartBox.series.length > 0
        anchors.fill: parent
        anchors.margins: 8

        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()

        onPaint: {
            var ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            var data = chartBox.series
            if (!data || data.length < 2) return

            var padL = 44
            var padR = 46
            var padT = 22
            var padB = 28
            var plotW = Math.max(40, width - padL - padR)
            var plotH = Math.max(40, height - padT - padB)
            var stepX = plotW / (data.length - 1)

            // Rejilla horizontal y etiquetas de ejes
            ctx.font = "10px Consolas"
            for (var g = 0; g <= 4; ++g) {
                var gy = padT + (plotH * g) / 4.0
                ctx.beginPath()
                ctx.strokeStyle = "#e2dcd0"
                ctx.lineWidth = 1
                ctx.moveTo(padL, gy)
                ctx.lineTo(padL + plotW, gy)
                ctx.stroke()

                ctx.fillStyle = "#6e685d"
                ctx.textAlign = "right"
                ctx.fillText((100 - g * 25) + "%", padL - 6, gy + 3)

                ctx.fillStyle = "#9c5a08"
                ctx.textAlign = "left"
                ctx.fillText(String(1000 - g * 250), padL + plotW + 6, gy + 3)
            }

            // Títulos de ejes
            ctx.font = "bold 10px Bahnschrift"
            ctx.fillStyle = "#433f38"
            ctx.textAlign = "left"
            ctx.fillText("Humedad (%) / Tª (escala 40 °C)", padL, 12)
            ctx.fillStyle = "#9c5a08"
            ctx.textAlign = "right"
            ctx.fillText("Radiación (W/m²)", padL + plotW, 12)

            // Etiquetas eje X
            ctx.font = "10px Consolas"
            ctx.fillStyle = "#6e685d"
            ctx.textAlign = "center"
            var stepLbl = Math.max(1, Math.floor(data.length / 6))
            for (var i = 0; i < data.length; ++i) {
                if (i % stepLbl === 0 || i === data.length - 1) {
                    ctx.fillText(data[i].label, padL + i * stepX, height - 8)
                }
            }

            // Dibujo de series activas
            var defs = [
                { on: chartBox.showHumNorte,  key: "humNorte",  color: "#215e3b", maxVal: 100.0 },
                { on: chartBox.showHumSur,    key: "humSur",    color: "#a61c22", maxVal: 100.0 },
                { on: chartBox.showRadiacion, key: "radiacion", color: "#b8730b", maxVal: 1000.0 },
                { on: chartBox.showTempInt,   key: "tempInt",   color: "#125b6e", maxVal: 40.0 },
                { on: chartBox.showTempExt,   key: "tempExt",   color: "#706a5f", maxVal: 40.0 }
            ]

            for (var d = 0; d < defs.length; ++d) {
                if (!defs[d].on) continue
                ctx.beginPath()
                ctx.strokeStyle = defs[d].color
                ctx.lineWidth = 2.2
                ctx.lineJoin = "round"
                for (var p = 0; p < data.length; ++p) {
                    var px = padL + p * stepX
                    var norm = Math.max(0, Math.min(1, data[p][defs[d].key] / defs[d].maxVal))
                    var py = padT + plotH * (1.0 - norm)
                    if (p === 0) ctx.moveTo(px, py)
                    else ctx.lineTo(px, py)
                }
                ctx.stroke()
            }

            // Guía vertical en hover
            if (chartBox.hoverIndex >= 0 && chartBox.hoverIndex < data.length) {
                var hx = padL + chartBox.hoverIndex * stepX
                ctx.beginPath()
                ctx.strokeStyle = "#1c1a17"
                ctx.lineWidth = 1
                ctx.setLineDash([3, 3])
                ctx.moveTo(hx, padT)
                ctx.lineTo(hx, padT + plotH)
                ctx.stroke()
                ctx.setLineDash([])
            }
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onPositionChanged: function(mouse) {
                var data = chartBox.series
                if (!data || data.length < 2) { chartBox.hoverIndex = -1; return }
                var padL = 44
                var padR = 46
                var plotW = Math.max(40, plotCanvas.width - padL - padR)
                var stepX = plotW / (data.length - 1)
                var idx = Math.round((mouse.x - padL) / stepX)
                if (idx >= 0 && idx < data.length) {
                    chartBox.hoverIndex = idx
                    tooltipBox.x = Math.min(chartBox.width - tooltipBox.width - 10, Math.max(10, mouse.x + 18))
                } else {
                    chartBox.hoverIndex = -1
                }
            }
            onExited: chartBox.hoverIndex = -1
        }
    }

    // Tooltip flotante con lectura sincronizada
    Rectangle {
        id: tooltipBox
        visible: chartBox.hoverIndex >= 0 && chartBox.hoverIndex < chartBox.series.length
        readonly property var pt: visible ? chartBox.series[chartBox.hoverIndex] : null
        y: 16
        width: tipCol.implicitWidth + 20
        height: tipCol.implicitHeight + 16
        radius: Theme.radiusSm
        color: Theme.consoleBg
        border.color: Theme.consoleBorder
        border.width: 1
        z: 5

        Column {
            id: tipCol
            anchors.centerIn: parent
            spacing: 2

            Text {
                text: tooltipBox.pt ? tooltipBox.pt.label : ""
                font.family: Theme.monoFamily
                font.pixelSize: 11
                font.bold: true
                color: Theme.consoleText
            }
            Text {
                text: tooltipBox.pt ? ("Suelo N: " + tooltipBox.pt.humNorte + "% · Sur: " + tooltipBox.pt.humSur + "%") : ""
                font.family: Theme.monoFamily
                font.pixelSize: 11
                color: "#d4cec2"
            }
            Text {
                text: tooltipBox.pt ? ("Radiación: " + tooltipBox.pt.radiacion + " W/m²") : ""
                font.family: Theme.monoFamily
                font.pixelSize: 11
                color: "#f0c980"
            }
            Text {
                text: tooltipBox.pt ? ("Tª Int: " + tooltipBox.pt.tempInt + " °C · Ext: " + tooltipBox.pt.tempExt + " °C") : ""
                font.family: Theme.monoFamily
                font.pixelSize: 11
                color: "#9fd6e3"
            }
        }
    }
}
