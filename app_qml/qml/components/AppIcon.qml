import QtQuick

// Librería centralizada de iconos vectoriales industriales (trazo uniforme, sin emojis, RNF-02)
Canvas {
    id: icon
    property string name: ""
    property color color: "#1c1a17"
    property real size: 18
    property real strokeWidth: 1.8

    implicitWidth: size
    implicitHeight: size
    width: size
    height: size

    onNameChanged: requestPaint()
    onColorChanged: requestPaint()
    onSizeChanged: requestPaint()
    onStrokeWidthChanged: requestPaint()
    onVisibleChanged: if (visible) requestPaint()

    onPaint: {
        var ctx = getContext("2d")
        ctx.reset()
        ctx.clearRect(0, 0, width, height)
        if (!name || width <= 0 || height <= 0) return

        var s = Math.min(width, height) / 24.0
        ctx.save()
        ctx.scale(s, s)
        ctx.strokeStyle = icon.color
        ctx.fillStyle = icon.color
        ctx.lineWidth = icon.strokeWidth
        ctx.lineCap = "round"
        ctx.lineJoin = "round"

        switch (name) {
        case "greenhouse":
            ctx.beginPath()
            ctx.moveTo(2.5, 20); ctx.lineTo(21.5, 20)
            ctx.moveTo(4.5, 20); ctx.lineTo(4.5, 9.5); ctx.lineTo(12, 4); ctx.lineTo(19.5, 9.5); ctx.lineTo(19.5, 20)
            ctx.moveTo(9, 20); ctx.lineTo(9, 13.5); ctx.lineTo(15, 13.5); ctx.lineTo(15, 20)
            ctx.stroke()
            break

        case "grid":
            ctx.beginPath()
            ctx.rect(3.5, 3.5, 7, 7)
            ctx.rect(13.5, 3.5, 7, 7)
            ctx.rect(3.5, 13.5, 7, 7)
            ctx.rect(13.5, 13.5, 7, 7)
            ctx.stroke()
            break

        case "bell":
            ctx.beginPath()
            ctx.moveTo(6, 16); ctx.lineTo(6, 10.5)
            ctx.arc(12, 10.5, 6, Math.PI, 0, false)
            ctx.lineTo(18, 16); ctx.lineTo(20, 18); ctx.lineTo(4, 18); ctx.closePath()
            ctx.stroke()
            ctx.beginPath()
            ctx.arc(12, 19.8, 1.8, 0, Math.PI, false)
            ctx.stroke()
            break

        case "bell-off":
            ctx.beginPath()
            ctx.moveTo(6, 16); ctx.lineTo(6, 10.5)
            ctx.arc(12, 10.5, 6, Math.PI, 0, false)
            ctx.lineTo(18, 16); ctx.lineTo(20, 18); ctx.lineTo(4, 18); ctx.closePath()
            ctx.stroke()
            ctx.beginPath()
            ctx.moveTo(4, 4); ctx.lineTo(20, 20)
            ctx.stroke()
            break

        case "chart":
            ctx.beginPath()
            ctx.moveTo(3.5, 4); ctx.lineTo(3.5, 20); ctx.lineTo(20.5, 20)
            ctx.moveTo(6.5, 15.5); ctx.lineTo(10.5, 11); ctx.lineTo(14.5, 13.5); ctx.lineTo(19.5, 7)
            ctx.stroke()
            break

        case "droplet":
            ctx.beginPath()
            ctx.moveTo(12, 3)
            ctx.bezierCurveTo(12, 3, 5.5, 10.8, 5.5, 14.8)
            ctx.arc(12, 14.8, 6.5, Math.PI, 0, true)
            ctx.bezierCurveTo(18.5, 10.8, 12, 3, 12, 3)
            ctx.closePath()
            ctx.stroke()
            break

        case "calendar":
            ctx.beginPath()
            ctx.rect(3.5, 5.5, 17, 15)
            ctx.moveTo(3.5, 10); ctx.lineTo(20.5, 10)
            ctx.moveTo(8, 3); ctx.lineTo(8, 7)
            ctx.moveTo(16, 3); ctx.lineTo(16, 7)
            ctx.stroke()
            ctx.fillRect(7.5, 13, 2.5, 2.5)
            ctx.fillRect(11, 13, 2.5, 2.5)
            ctx.fillRect(14.5, 13, 2.5, 2.5)
            break

        case "thermometer":
            ctx.beginPath()
            ctx.moveTo(10, 14.2); ctx.lineTo(10, 5.5)
            ctx.arc(12, 5.5, 2, Math.PI, 0, false)
            ctx.lineTo(14, 14.2)
            ctx.arc(12, 17, 3.6, -0.9, Math.PI + 0.9, false)
            ctx.closePath()
            ctx.stroke()
            ctx.beginPath()
            ctx.arc(12, 17, 1.4, 0, Math.PI * 2)
            ctx.fill()
            ctx.beginPath()
            ctx.moveTo(12, 15.5); ctx.lineTo(12, 10)
            ctx.stroke()
            break

        case "sun":
            ctx.beginPath()
            ctx.arc(12, 12, 4.2, 0, Math.PI * 2)
            ctx.stroke()
            var rays = [0, 45, 90, 135, 180, 225, 270, 315]
            for (var r = 0; r < rays.length; ++r) {
                var rad = rays[r] * Math.PI / 180.0
                ctx.beginPath()
                ctx.moveTo(12 + Math.cos(rad) * 6.8, 12 + Math.sin(rad) * 6.8)
                ctx.lineTo(12 + Math.cos(rad) * 9.5, 12 + Math.sin(rad) * 9.5)
                ctx.stroke()
            }
            break

        case "soil":
            // Capas de suelo y gota/raíz
            ctx.beginPath()
            ctx.moveTo(3, 13.5); ctx.lineTo(21, 13.5)
            ctx.moveTo(4.5, 17); ctx.lineTo(19.5, 17)
            ctx.moveTo(7, 20.5); ctx.lineTo(17, 20.5)
            // Brote
            ctx.moveTo(12, 13.5); ctx.lineTo(12, 6.5)
            ctx.moveTo(12, 9.5); ctx.quadraticCurveTo(8, 9, 7.5, 5.5); ctx.quadraticCurveTo(11, 5.5, 12, 9.5)
            ctx.moveTo(12, 8.5); ctx.quadraticCurveTo(16, 8, 16.5, 4.5); ctx.quadraticCurveTo(13, 4.5, 12, 8.5)
            ctx.stroke()
            break

        case "clock":
            ctx.beginPath()
            ctx.arc(12, 12, 8.5, 0, Math.PI * 2)
            ctx.moveTo(12, 7.5); ctx.lineTo(12, 12); ctx.lineTo(15.5, 14)
            ctx.stroke()
            break

        case "flame":
            // Calefacción
            ctx.beginPath()
            ctx.moveTo(12, 3)
            ctx.bezierCurveTo(16.5, 7.5, 18.5, 11.2, 18, 15)
            ctx.bezierCurveTo(17.5, 18.8, 15, 21, 12, 21)
            ctx.bezierCurveTo(9, 21, 6.5, 18.8, 6, 15)
            ctx.bezierCurveTo(5.5, 12, 7.5, 9.2, 9.5, 7.5)
            ctx.bezierCurveTo(9.5, 10, 11, 10.5, 11, 10.5)
            ctx.bezierCurveTo(10.5, 7.5, 11.5, 4.8, 12, 3)
            ctx.closePath()
            ctx.stroke()
            break

        case "window":
            // Ventanas cenitales
            ctx.beginPath()
            ctx.rect(4, 5, 16, 14)
            ctx.moveTo(12, 5); ctx.lineTo(12, 19)
            ctx.moveTo(4, 12); ctx.lineTo(20, 12)
            ctx.stroke()
            break

        case "shade":
            // Mallas de sombreo (lamas/persiana)
            ctx.beginPath()
            ctx.moveTo(3.5, 5); ctx.lineTo(20.5, 5)
            ctx.moveTo(4.5, 9.5); ctx.lineTo(19.5, 9.5)
            ctx.moveTo(4.5, 14); ctx.lineTo(19.5, 14)
            ctx.moveTo(6.5, 18.5); ctx.lineTo(17.5, 18.5)
            ctx.moveTo(8, 5); ctx.lineTo(8, 14)
            ctx.moveTo(16, 5); ctx.lineTo(16, 14)
            ctx.stroke()
            break

        case "pump":
            // Bomba de riego (turbina circular con entrada/salida)
            ctx.beginPath()
            ctx.arc(12, 13, 6.5, 0, Math.PI * 2)
            ctx.moveTo(12, 6.5); ctx.lineTo(19.5, 6.5)
            ctx.moveTo(3.5, 19.5); ctx.lineTo(20.5, 19.5)
            ctx.stroke()
            ctx.beginPath()
            ctx.arc(12, 13, 2, 0, Math.PI * 2)
            ctx.fill()
            break

        case "hand":
            // Modo Manual
            ctx.beginPath()
            ctx.moveTo(8, 12.5); ctx.lineTo(8, 6.5)
            ctx.moveTo(11, 11.5); ctx.lineTo(11, 4.5)
            ctx.moveTo(14, 11.5); ctx.lineTo(14, 5.5)
            ctx.moveTo(17, 13); ctx.lineTo(17, 8)
            ctx.moveTo(6, 13); ctx.lineTo(6, 16)
            ctx.quadraticCurveTo(6, 20, 11.5, 20)
            ctx.lineTo(14.5, 20)
            ctx.quadraticCurveTo(18.5, 20, 18.5, 15.5)
            ctx.lineTo(18.5, 11.5)
            ctx.stroke()
            break

        case "auto":
            // Flecha circular automático
            ctx.beginPath()
            ctx.arc(12, 12, 7.2, 0.35, Math.PI * 1.78, false)
            ctx.stroke()
            ctx.beginPath()
            ctx.moveTo(15.5, 4.5); ctx.lineTo(18.2, 7.8); ctx.lineTo(14.2, 8.6)
            ctx.stroke()
            break

        case "check":
            ctx.beginPath()
            ctx.arc(12, 12, 8.5, 0, Math.PI * 2)
            ctx.stroke()
            ctx.beginPath()
            ctx.moveTo(8.2, 12.4); ctx.lineTo(11, 15.2); ctx.lineTo(16.2, 9.4)
            ctx.stroke()
            break

        case "alert":
            // Triángulo crítico
            ctx.beginPath()
            ctx.moveTo(12, 3.5); ctx.lineTo(21, 19.5); ctx.lineTo(3, 19.5); ctx.closePath()
            ctx.stroke()
            ctx.beginPath()
            ctx.moveTo(12, 9.5); ctx.lineTo(12, 14)
            ctx.stroke()
            ctx.fillRect(11.1, 16, 1.8, 1.8)
            break

        case "warn":
            // Círculo advertencia
            ctx.beginPath()
            ctx.arc(12, 12, 8.5, 0, Math.PI * 2)
            ctx.stroke()
            ctx.beginPath()
            ctx.moveTo(12, 7.8); ctx.lineTo(12, 13.2)
            ctx.stroke()
            ctx.fillRect(11.1, 15.3, 1.8, 1.8)
            break

        case "sensor-off":
            // Rombo tachado sensor sin datos
            ctx.beginPath()
            ctx.moveTo(12, 3); ctx.lineTo(21, 12); ctx.lineTo(12, 21); ctx.lineTo(3, 12); ctx.closePath()
            ctx.stroke()
            ctx.beginPath()
            ctx.moveTo(8.5, 15.5); ctx.lineTo(15.5, 8.5)
            ctx.stroke()
            break

        case "trend-up":
            ctx.beginPath()
            ctx.moveTo(4.5, 16.5); ctx.lineTo(10.5, 10.5); ctx.lineTo(14, 13.5); ctx.lineTo(19.5, 7.5)
            ctx.moveTo(14.5, 7.5); ctx.lineTo(19.5, 7.5); ctx.lineTo(19.5, 12.5)
            ctx.stroke()
            break

        case "trend-down":
            ctx.beginPath()
            ctx.moveTo(4.5, 7.5); ctx.lineTo(10.5, 13.5); ctx.lineTo(14, 10.5); ctx.lineTo(19.5, 16.5)
            ctx.moveTo(14.5, 16.5); ctx.lineTo(19.5, 16.5); ctx.lineTo(19.5, 11.5)
            ctx.stroke()
            break

        case "trend-flat":
            ctx.beginPath()
            ctx.moveTo(4.5, 12); ctx.lineTo(19.5, 12)
            ctx.moveTo(15.5, 8.5); ctx.lineTo(19.5, 12); ctx.lineTo(15.5, 15.5)
            ctx.stroke()
            break

        case "play":
            ctx.beginPath()
            ctx.moveTo(7.5, 5.5); ctx.lineTo(18.5, 12); ctx.lineTo(7.5, 18.5); ctx.closePath()
            ctx.fill()
            break

        case "pause":
            ctx.fillRect(6.5, 5.5, 3.8, 13)
            ctx.fillRect(13.7, 5.5, 3.8, 13)
            break

        case "stop":
            ctx.fillRect(6, 6, 12, 12)
            break

        case "back":
            ctx.beginPath()
            ctx.moveTo(19, 12); ctx.lineTo(5.5, 12)
            ctx.moveTo(11, 6.5); ctx.lineTo(5.5, 12); ctx.lineTo(11, 17.5)
            ctx.stroke()
            break

        case "arrow-right":
            ctx.beginPath()
            ctx.moveTo(5, 12); ctx.lineTo(18.5, 12)
            ctx.moveTo(13, 6.5); ctx.lineTo(18.5, 12); ctx.lineTo(13, 17.5)
            ctx.stroke()
            break

        case "sliders":
            ctx.beginPath()
            ctx.moveTo(4, 7); ctx.lineTo(20, 7)
            ctx.moveTo(4, 12); ctx.lineTo(20, 12)
            ctx.moveTo(4, 17); ctx.lineTo(20, 17)
            ctx.stroke()
            ctx.fillRect(7.5, 5, 3, 4)
            ctx.fillRect(14, 10, 3, 4)
            ctx.fillRect(9.5, 15, 3, 4)
            break

        case "list":
            ctx.beginPath()
            ctx.moveTo(8, 7); ctx.lineTo(20, 7)
            ctx.moveTo(8, 12); ctx.lineTo(20, 12)
            ctx.moveTo(8, 17); ctx.lineTo(20, 17)
            ctx.stroke()
            ctx.fillRect(4, 6, 2, 2)
            ctx.fillRect(4, 11, 2, 2)
            ctx.fillRect(4, 16, 2, 2)
            break

        case "trash":
            ctx.beginPath()
            ctx.moveTo(5, 7); ctx.lineTo(19, 7)
            ctx.moveTo(9.5, 7); ctx.lineTo(9.5, 4.5); ctx.lineTo(14.5, 4.5); ctx.lineTo(14.5, 7)
            ctx.moveTo(7, 7); ctx.lineTo(8, 19.5); ctx.lineTo(16, 19.5); ctx.lineTo(17, 7)
            ctx.moveTo(10.5, 10.5); ctx.lineTo(10.5, 16)
            ctx.moveTo(13.5, 10.5); ctx.lineTo(13.5, 16)
            ctx.stroke()
            break

        case "plus":
            ctx.beginPath()
            ctx.moveTo(12, 5); ctx.lineTo(12, 19)
            ctx.moveTo(5, 12); ctx.lineTo(19, 12)
            ctx.stroke()
            break

        case "shield":
            ctx.beginPath()
            ctx.moveTo(12, 3.5); ctx.lineTo(19, 6.5); ctx.lineTo(19, 12)
            ctx.quadraticCurveTo(19, 17.5, 12, 20.5)
            ctx.quadraticCurveTo(5, 17.5, 5, 12)
            ctx.lineTo(5, 6.5); ctx.closePath()
            ctx.stroke()
            ctx.beginPath()
            ctx.moveTo(9, 12); ctx.lineTo(11.2, 14.2); ctx.lineTo(15.2, 9.8)
            ctx.stroke()
            break

        case "chevron-down":
            ctx.beginPath()
            ctx.moveTo(6, 9); ctx.lineTo(12, 15); ctx.lineTo(18, 9)
            ctx.stroke()
            break

        case "chevron-up":
            ctx.beginPath()
            ctx.moveTo(6, 15); ctx.lineTo(12, 9); ctx.lineTo(18, 15)
            ctx.stroke()
            break

        default:
            ctx.beginPath()
            ctx.arc(12, 12, 6, 0, Math.PI * 2)
            ctx.stroke()
            break
        }

        ctx.restore()
    }
}
