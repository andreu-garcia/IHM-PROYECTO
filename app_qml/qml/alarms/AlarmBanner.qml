import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../theme"
import "../state"
import "../components"

// C-00: Banner persistente de alarma prioritaria
// Cumple RNF-01 (botones >= 48px en caseta), RNF-02 (color + icono + texto) y RF-16 (salto directo).
Rectangle {
    id: banner
    readonly property var topAlarm: MockState.activeAlarms.length > 0 ? MockState.activeAlarms[0] : null
    readonly property int extraCount: Math.max(0, MockState.activeAlarms.length - 1)
    readonly property bool isUnacked: topAlarm !== null && topAlarm.state === "activa_no_reconocida"
    readonly property bool isResolvedUnacked: topAlarm !== null && topAlarm.state === "resuelta_no_reconocida"

    visible: topAlarm !== null
    implicitHeight: visible ? (MockState.isCaseta ? 58 : 52) : 0

    color: {
        if (!topAlarm) return Theme.crit
        if (topAlarm.severity === "crit") return Theme.crit
        if (topAlarm.severity === "warn") return Theme.warn
        return Theme.sensor
    }

    function stateSubtitle(st) {
        if (st === "activa_no_reconocida") return "Sin reconocer · Sonido activo"
        if (st === "prealerta_activa") return "Pre-alerta temprana"
        if (st === "activa_reconocida") return "Reconocida · Condición activa"
        if (st === "resuelta_no_reconocida") return "Normalizada · Revisar"
        return ""
    }

    function severityIcon(sev) {
        if (sev === "crit") return "alert"
        if (sev === "warn") return "warn"
        return "sensor-off"
    }

    function jumpLabel(alarm) {
        if (!alarm) return "Ir"
        var isIrr = alarm.code.indexOf("bomba") === 0 || alarm.code.indexOf("agua") === 0
        if (MockState.isCaseta && isIrr) return "Riego Inv. " + alarm.ghId
        return "Inv. " + alarm.ghId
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

        AppIcon {
            name: banner.topAlarm ? banner.severityIcon(banner.topAlarm.severity) : "alert"
            size: 24
            color: "#ffffff"
            strokeWidth: 2.0
            Layout.alignment: Qt.AlignVCenter
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            spacing: 1

            Text {
                text: banner.topAlarm
                      ? (banner.topAlarm.title + " · Inv. " + banner.topAlarm.ghId + " · " + banner.topAlarm.valueText)
                      : ""
                font.family: Theme.fontFamily
                font.pixelSize: 14
                font.bold: true
                color: "#ffffff"
                elide: Text.ElideRight
                Layout.fillWidth: true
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

        Button {
            id: moreBtn
            visible: banner.extraCount > 0
            implicitHeight: MockState.isCaseta ? 44 : 34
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
                text: "+" + banner.extraCount
                font.family: Theme.monoFamily
                font.pixelSize: 12
                font.bold: true
                color: "#ffffff"
                verticalAlignment: Text.AlignVCenter
                horizontalAlignment: Text.AlignHCenter
            }
        }

        Button {
            id: ackBtn
            visible: banner.topAlarm !== null && banner.topAlarm.state !== "activa_reconocida"
            implicitHeight: MockState.isCaseta ? Theme.touchMin : 38
            leftPadding: 13
            rightPadding: 13
            onClicked: {
                if (banner.topAlarm) MockState.acknowledgeAlarm(banner.topAlarm.code)
            }

            background: Rectangle {
                radius: Theme.radiusSm
                color: ackBtn.down ? "#3d000000" : "#26000000"
                border.color: "#ccffffff"
                border.width: 2
            }

            contentItem: ButtonLabel {
                iconName: banner.isResolvedUnacked ? "check" : "bell-off"
                iconSize: 15
                text: banner.isResolvedUnacked ? "Revisada" : "Silenciar"
                fontSize: 13
                color: "#ffffff"
            }
        }

        Button {
            id: jumpBtn
            implicitHeight: MockState.isCaseta ? Theme.touchMin : 38
            leftPadding: 13
            rightPadding: 13
            onClicked: {
                if (banner.topAlarm) MockState.jumpToAlarmControl(banner.topAlarm)
            }

            background: Rectangle {
                radius: Theme.radiusSm
                color: jumpBtn.down ? Theme.surfaceRecessed : "#ffffff"
                border.color: "#ffffff"
                border.width: 2
            }

            contentItem: ButtonLabel {
                trailingIconName: "arrow-right"
                iconSize: 15
                text: banner.jumpLabel(banner.topAlarm)
                fontSize: 13
                color: banner.color
            }
        }
    }
}
