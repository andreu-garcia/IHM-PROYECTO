import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../theme"
import "../state"

// C-00: Banner persistente de alarma prioritaria
// Cumple RNF-01 (botones >= 48px en caseta), RNF-02 (color + forma + texto) y RF-16 (acceso contextual).
Rectangle {
    id: banner
    readonly property var topAlarm: MockState.activeAlarms.length > 0 ? MockState.activeAlarms[0] : null
    readonly property int extraCount: Math.max(0, MockState.activeAlarms.length - 1)
    readonly property bool isUnacked: topAlarm !== null && topAlarm.state === "activa_no_reconocida"
    readonly property bool isResolvedUnacked: topAlarm !== null && topAlarm.state === "resuelta_no_reconocida"

    visible: topAlarm !== null
    implicitHeight: visible ? (MockState.isCaseta ? 58 : 54) : 0

    color: {
        if (!topAlarm) return Theme.crit
        if (topAlarm.severity === "crit") return Theme.crit
        if (topAlarm.severity === "warn") return Theme.warn
        return Theme.sensor
    }

    function stateSubtitle(st) {
        if (st === "activa_no_reconocida") return "Alarma activa · Sonido activo (sin reconocer)"
        if (st === "prealerta_activa") return "Pre-alerta temprana activa · Seguimiento recomendado"
        if (st === "activa_reconocida") return "Alarma reconocida · Condición aún activa"
        if (st === "resuelta_no_reconocida") return "Condición normalizada · Pendiente de revisión"
        return ""
    }

    function jumpLabel(alarm) {
        if (!alarm) return "Ir al control"
        var isIrr = alarm.code.indexOf("bomba") === 0 || alarm.code.indexOf("agua") === 0
        if (MockState.isCaseta && isIrr) return "Ir a Riego Inv. " + alarm.ghId
        return "Ir a Inv. " + alarm.ghId
    }

    // Pulso discreto en el borde izquierdo mientras la alarma no ha sido reconocida
    Rectangle {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: 5
        color: "#ffffff"
        opacity: banner.isUnacked ? pulseVal : 0.35

        property real pulseVal: 1.0
        SequentialAnimation on pulseVal {
            running: banner.visible && banner.isUnacked
            loops: Animation.Infinite
            NumberAnimation { from: 1.0; to: 0.25; duration: 650; easing.type: Easing.InOutQuad }
            NumberAnimation { from: 0.25; to: 1.0; duration: 650; easing.type: Easing.InOutQuad }
        }
    }

    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 2
        color: Qt.darker(banner.color, 1.35)
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 16
        anchors.rightMargin: 14
        spacing: 12

        // Icono geométrico redundante (RNF-02: sin emojis)
        Canvas {
            id: sevIcon
            Layout.preferredWidth: 26
            Layout.preferredHeight: 26
            Layout.alignment: Qt.AlignVCenter

            property string sev: banner.topAlarm ? banner.topAlarm.severity : ""
            onSevChanged: requestPaint()

            onPaint: {
                var ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = "#ffffff"
                ctx.fillStyle = "#ffffff"
                ctx.lineWidth = 2
                ctx.lineCap = "round"
                ctx.lineJoin = "round"

                if (sev === "crit") {
                    // Triángulo de alarma crítica
                    ctx.beginPath()
                    ctx.moveTo(13, 3)
                    ctx.lineTo(24, 22)
                    ctx.lineTo(2, 22)
                    ctx.closePath()
                    ctx.stroke()
                    ctx.beginPath()
                    ctx.moveTo(13, 10)
                    ctx.lineTo(13, 15.5)
                    ctx.stroke()
                    ctx.fillRect(11.9, 17.8, 2.2, 2.2)
                } else if (sev === "warn") {
                    // Círculo de pre-alerta
                    ctx.beginPath()
                    ctx.arc(13, 13, 10, 0, Math.PI * 2)
                    ctx.stroke()
                    ctx.beginPath()
                    ctx.moveTo(13, 8)
                    ctx.lineTo(13, 14)
                    ctx.stroke()
                    ctx.fillRect(11.9, 16.5, 2.2, 2.2)
                } else {
                    // Rombo de sensor sin datos
                    ctx.beginPath()
                    ctx.moveTo(13, 2.5)
                    ctx.lineTo(23.5, 13)
                    ctx.lineTo(13, 23.5)
                    ctx.lineTo(2.5, 13)
                    ctx.closePath()
                    ctx.stroke()
                    ctx.beginPath()
                    ctx.moveTo(9, 17)
                    ctx.lineTo(17, 9)
                    ctx.stroke()
                }
            }
        }

        // Descripción de la alarma prioritaria
        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            spacing: 1

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Text {
                    text: banner.topAlarm
                          ? (banner.topAlarm.title + " — " + banner.topAlarm.ghName + " · " + banner.topAlarm.valueText)
                          : ""
                    font.family: Theme.fontFamily
                    font.pixelSize: 14
                    font.bold: true
                    color: "#ffffff"
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
            }

            Text {
                text: banner.topAlarm ? banner.stateSubtitle(banner.topAlarm.state) : ""
                font.family: Theme.fontFamily
                font.pixelSize: 12
                color: "#f2ece4"
                elide: Text.ElideRight
                Layout.fillWidth: true
            }
        }

        // Contador de alarmas simultáneas (+N más)
        Button {
            id: moreBtn
            visible: banner.extraCount > 0
            implicitHeight: MockState.isCaseta ? 42 : 34
            leftPadding: 10
            rightPadding: 10
            onClicked: MockState.navigate("c03")

            background: Rectangle {
                radius: Theme.radiusSm
                color: moreBtn.down ? "#33000000" : "#22000000"
                border.color: "#88ffffff"
                border.width: 1
            }

            contentItem: Text {
                text: "+" + banner.extraCount + " más"
                font.family: Theme.monoFamily
                font.pixelSize: 12
                font.bold: true
                color: "#ffffff"
                verticalAlignment: Text.AlignVCenter
                horizontalAlignment: Text.AlignHCenter
            }
        }

        // Botón Silenciar / Marcar revisada
        Button {
            id: ackBtn
            visible: banner.topAlarm !== null && banner.topAlarm.state !== "activa_reconocida"
            implicitHeight: MockState.isCaseta ? Theme.touchMin : 38
            leftPadding: 14
            rightPadding: 14
            onClicked: {
                if (banner.topAlarm) {
                    MockState.acknowledgeAlarm(banner.topAlarm.code)
                }
            }

            background: Rectangle {
                radius: Theme.radiusSm
                color: ackBtn.down ? "#3d000000" : "#26000000"
                border.color: "#ccffffff"
                border.width: 2
            }

            contentItem: Text {
                text: banner.isResolvedUnacked ? "Marcar revisada" : "Silenciar"
                font.family: Theme.fontFamily
                font.pixelSize: 13
                font.bold: true
                color: "#ffffff"
                verticalAlignment: Text.AlignVCenter
                horizontalAlignment: Text.AlignHCenter
            }
        }

        // Botón de salto contextual directo al actuador / invernadero (RF-16)
        Button {
            id: jumpBtn
            implicitHeight: MockState.isCaseta ? Theme.touchMin : 38
            leftPadding: 14
            rightPadding: 14
            onClicked: {
                if (banner.topAlarm) {
                    MockState.jumpToAlarmControl(banner.topAlarm)
                }
            }

            background: Rectangle {
                radius: Theme.radiusSm
                color: jumpBtn.down ? Theme.surfaceRecessed : "#ffffff"
                border.color: "#ffffff"
                border.width: 2
            }

            contentItem: Text {
                text: banner.jumpLabel(banner.topAlarm)
                font.family: Theme.fontFamily
                font.pixelSize: 13
                font.bold: true
                color: banner.color
                verticalAlignment: Text.AlignVCenter
                horizontalAlignment: Text.AlignHCenter
            }
        }
    }
}
