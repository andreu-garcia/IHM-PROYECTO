pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../theme"
import "../state"
import "../components"

// C-03: Vista de Alarmas, Avisos e Histórico Auditable
// - En Caseta (1024x600): enfoque directo en alarmas activas con botones táctiles >= 48px
//   y botón desplegable para consultar las últimas incidencias.
// - En Oficina (1920x1080): distribución en 2 columnas a altura completa (Alarmas activas | Histórico filtrable).
Item {
    id: alarmsView

    function severityColor(sev) {
        if (sev === "crit") return Theme.crit
        if (sev === "warn") return Theme.warn
        if (sev === "sensor") return Theme.sensor
        return Theme.primary
    }

    function severityBg(sev) {
        if (sev === "crit") return Theme.critBg
        if (sev === "warn") return Theme.warnBg
        if (sev === "sensor") return Theme.sensorBg
        return Theme.surfaceSubtle
    }

    function severityBorder(sev) {
        if (sev === "crit") return Theme.critBorder
        if (sev === "warn") return Theme.warnBorder
        if (sev === "sensor") return Theme.sensorBorder
        return Theme.border
    }

    function stateLabel(st) {
        if (st === "activa_no_reconocida") return "Sin reconocer"
        if (st === "prealerta_activa") return "Pre-alerta"
        if (st === "activa_reconocida") return "Reconocida"
        if (st === "resuelta_no_reconocida") return "Normalizada · Revisar"
        return "Activa"
    }

    function stateVariant(st, sev) {
        if (st === "resuelta_no_reconocida") return "ok"
        if (st === "prealerta_activa") return "warn"
        if (sev === "sensor") return "sensor"
        if (sev === "crit") return "crit"
        return "warn"
    }

    function jumpText(alarm) {
        if (!alarm) return "Ir al control"
        var isIrr = alarm.code.indexOf("bomba") === 0 || alarm.code.indexOf("agua") === 0
        if (MockState.isCaseta && isIrr) return "Ir a Riego Inv. " + alarm.ghId
        return "Ir a Inv. " + alarm.ghId
    }

    // Tarjeta reutilizable de alarma activa / pendiente
    component AlarmCard: Rectangle {
        id: card
        required property var alarmData

        readonly property bool isResolvedUnacked: alarmData.state === "resuelta_no_reconocida"
        readonly property bool canAck: alarmData.state !== "activa_reconocida"

        width: ListView.view ? ListView.view.width : 400
        implicitHeight: cardRow.implicitHeight + (MockState.isCaseta ? 24 : 22)
        color: Theme.surface
        border.color: alarmsView.severityBorder(card.alarmData.severity)
        border.width: 1
        radius: Theme.radius

        // Franja izquierda codificada por severidad
        Rectangle {
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: 5
            color: alarmsView.severityColor(card.alarmData.severity)
        }

        RowLayout {
            id: cardRow
            anchors.fill: parent
            anchors.leftMargin: 16
            anchors.rightMargin: 14
            anchors.topMargin: 11
            anchors.bottomMargin: 11
            spacing: 12

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 5

                // Cabecera: Título + Invernadero + Badge de estado
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Text {
                        text: card.alarmData.title
                        font.family: Theme.fontFamily
                        font.pixelSize: MockState.isCaseta ? 16 : 15
                        font.bold: true
                        color: alarmsView.severityColor(card.alarmData.severity)
                    }

                    Text {
                        text: "·  " + card.alarmData.ghName
                        font.family: Theme.fontFamily
                        font.pixelSize: 14
                        font.bold: true
                        color: Theme.text
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }

                    StatusBadge {
                        text: alarmsView.stateLabel(card.alarmData.state)
                        variant: alarmsView.stateVariant(card.alarmData.state, card.alarmData.severity)
                    }
                }

                // Lectura numérica destacada + detalle técnico
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Rectangle {
                        color: alarmsView.severityBg(card.alarmData.severity)
                        border.color: alarmsView.severityBorder(card.alarmData.severity)
                        border.width: 1
                        radius: 2
                        implicitHeight: 24
                        implicitWidth: valTxt.implicitWidth + 12

                        Text {
                            id: valTxt
                            anchors.centerIn: parent
                            text: card.alarmData.valueText
                            font.family: Theme.monoFamily
                            font.pixelSize: 12
                            font.bold: true
                            color: alarmsView.severityColor(card.alarmData.severity)
                        }
                    }

                    Text {
                        text: card.alarmData.detail
                        font.family: Theme.fontFamily
                        font.pixelSize: 13
                        color: Theme.textSecondary
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }
                }

                // Metadatos temporales (visibles en Oficina para auditoría)
                RowLayout {
                    visible: !MockState.isCaseta
                    spacing: 14

                    Text {
                        text: "Inicio: " + card.alarmData.startTime
                        font.family: Theme.monoFamily
                        font.pixelSize: 11
                        color: Theme.textMuted
                    }

                    Text {
                        visible: card.alarmData.ackTime.length > 0
                        text: "Acuse: " + card.alarmData.ackTime
                        font.family: Theme.monoFamily
                        font.pixelSize: 11
                        color: Theme.primary
                    }
                }
            }

            // Acciones de la alarma (Silenciar/Revisar + Ir al control)
            RowLayout {
                Layout.alignment: Qt.AlignVCenter
                spacing: 8

                Button {
                    id: cardAckBtn
                    visible: card.canAck
                    implicitHeight: MockState.isCaseta ? Theme.touchMin : 38
                    leftPadding: 14
                    rightPadding: 14
                    onClicked: MockState.acknowledgeAlarm(card.alarmData.code)

                    background: Rectangle {
                        radius: Theme.radiusSm
                        color: cardAckBtn.down ? Theme.surfaceRecessed : Theme.surfaceSubtle
                        border.color: Theme.borderStrong
                        border.width: 2
                    }

                    contentItem: Text {
                        text: card.isResolvedUnacked ? "Marcar revisada" : "Silenciar"
                        font.family: Theme.fontFamily
                        font.pixelSize: 13
                        font.bold: true
                        color: Theme.text
                        verticalAlignment: Text.AlignVCenter
                        horizontalAlignment: Text.AlignHCenter
                    }
                }

                Button {
                    id: cardJumpBtn
                    implicitHeight: MockState.isCaseta ? Theme.touchMin : 38
                    leftPadding: 14
                    rightPadding: 14
                    onClicked: MockState.jumpToAlarmControl(card.alarmData)

                    background: Rectangle {
                        radius: Theme.radiusSm
                        color: cardJumpBtn.down ? Theme.primaryHover : Theme.primary
                        border.color: Theme.primaryHover
                        border.width: 2
                    }

                    contentItem: Text {
                        text: alarmsView.jumpText(card.alarmData)
                        font.family: Theme.fontFamily
                        font.pixelSize: 13
                        font.bold: true
                        color: "#ffffff"
                        verticalAlignment: Text.AlignVCenter
                        horizontalAlignment: Text.AlignHCenter
                    }
                }
            }
        }
    }

    // Estado vacío limpio cuando no hay alarmas activas
    component EmptyAlarmsBox: Rectangle {
        color: Theme.surfaceSubtle
        border.color: Theme.okBorder
        border.width: 1
        radius: Theme.radius

        ColumnLayout {
            anchors.centerIn: parent
            spacing: 8
            width: Math.min(440, parent.width - 32)

            Canvas {
                Layout.preferredWidth: 36
                Layout.preferredHeight: 36
                Layout.alignment: Qt.AlignHCenter
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = Theme.ok
                    ctx.lineWidth = 2.4
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.arc(18, 18, 15, 0, Math.PI * 2)
                    ctx.stroke()
                    ctx.beginPath()
                    ctx.moveTo(11, 18.5)
                    ctx.lineTo(15.8, 23.2)
                    ctx.lineTo(25.5, 13)
                    ctx.stroke()
                }
            }

            Text {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: "Sin alarmas activas"
                font.family: Theme.fontFamily
                font.pixelSize: 17
                font.bold: true
                color: Theme.ok
            }

            Text {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                text: "Todos los invernaderos y sectores de riego operan dentro de los límites establecidos."
                font.family: Theme.fontFamily
                font.pixelSize: 13
                color: Theme.textSecondary
            }
        }
    }

    // Botón de filtro de auditoría (Oficina)
    component FilterChip: Button {
        id: chip
        property string filterKey: "all"
        property string chipLabel: ""
        readonly property bool active: MockState.auditFilter === filterKey

        implicitHeight: 30
        leftPadding: 11
        rightPadding: 11
        onClicked: MockState.auditFilter = filterKey

        background: Rectangle {
            radius: Theme.radiusSm
            color: chip.active ? Theme.primary : (chip.hovered ? Theme.surfaceRecessed : Theme.surfaceSubtle)
            border.color: chip.active ? Theme.primaryHover : Theme.border
            border.width: 1
        }

        contentItem: Text {
            text: chip.chipLabel
            font.family: Theme.fontFamily
            font.pixelSize: 12
            font.bold: true
            color: chip.active ? "#ffffff" : Theme.textSecondary
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignHCenter
        }
    }

    // =========================================================================
    // DISEÑO CASETA (1024x600): columna única escueta + últimas incidencias opcionales
    // =========================================================================
    ColumnLayout {
        visible: MockState.isCaseta
        anchors.fill: parent
        spacing: 10

        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: Theme.surface
            border.color: Theme.border
            border.width: 1
            radius: Theme.radius

            ColumnLayout {
                anchors.fill: parent
                spacing: 0

                // Cabecera del panel de Caseta
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 54
                    color: Theme.surfaceSubtle

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 14
                        anchors.rightMargin: 12
                        spacing: 10

                        Text {
                            text: "ALARMAS Y AVISOS ACTIVOS"
                            font.family: Theme.fontFamily
                            font.pixelSize: 14
                            font.bold: true
                            font.letterSpacing: 0.5
                            color: Theme.text
                        }

                        StatusBadge {
                            text: MockState.activeAlarms.length === 0
                                  ? "Normal"
                                  : (MockState.activeAlarms.length + (MockState.activeAlarms.length === 1 ? " activa" : " activas"))
                            variant: MockState.activeAlarms.length === 0
                                     ? "ok"
                                     : (MockState.activeAlarms[0].severity === "crit" ? "crit"
                                        : (MockState.activeAlarms[0].severity === "sensor" ? "sensor" : "warn"))
                        }

                        Item { Layout.fillWidth: true }

                        Button {
                            id: histToggleBtn
                            implicitHeight: 40
                            leftPadding: 12
                            rightPadding: 12
                            onClicked: MockState.showCasetaHistory = !MockState.showCasetaHistory

                            background: Rectangle {
                                radius: Theme.radiusSm
                                color: MockState.showCasetaHistory ? Theme.primarySoft : Theme.surface
                                border.color: MockState.showCasetaHistory ? Theme.primaryBorder : Theme.borderStrong
                                border.width: 1
                            }

                            contentItem: Text {
                                text: MockState.showCasetaHistory ? "Ocultar últimas incidencias" : "Ver últimas incidencias"
                                font.family: Theme.fontFamily
                                font.pixelSize: 13
                                font.bold: true
                                color: MockState.showCasetaHistory ? Theme.primary : Theme.text
                                verticalAlignment: Text.AlignVCenter
                            }
                        }
                    }

                    Rectangle {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        height: 1
                        color: Theme.borderSubtle
                    }
                }

                // Cuerpo principal: lista de alarmas activas o estado vacío
                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.margins: 12

                    EmptyAlarmsBox {
                        visible: MockState.activeAlarms.length === 0
                        anchors.fill: parent
                    }

                    ListView {
                        visible: MockState.activeAlarms.length > 0
                        anchors.fill: parent
                        clip: true
                        spacing: 10
                        model: MockState.activeAlarms

                        delegate: AlarmCard {
                            required property var modelData
                            alarmData: modelData
                        }

                        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
                    }
                }
            }
        }

        // Panel desplegable de últimas incidencias en Caseta
        Rectangle {
            visible: MockState.showCasetaHistory
            Layout.fillWidth: true
            Layout.preferredHeight: 170
            color: Theme.surface
            border.color: Theme.border
            border.width: 1
            radius: Theme.radius

            ColumnLayout {
                anchors.fill: parent
                spacing: 0

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 34
                    color: Theme.surfaceSubtle

                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 14
                        anchors.verticalCenter: parent.verticalCenter
                        text: "ÚLTIMAS INCIDENCIAS REGISTRADAS"
                        font.family: Theme.fontFamily
                        font.pixelSize: 12
                        font.bold: true
                        font.letterSpacing: 0.5
                        color: Theme.textSecondary
                    }

                    Rectangle {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        height: 1
                        color: Theme.borderSubtle
                    }
                }

                ListView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    model: MockState.auditLog.slice(0, 8)

                    delegate: Rectangle {
                        id: histRow
                        required property var modelData
                        required property int index
                        width: ListView.view ? ListView.view.width : 400
                        height: 32
                        color: histRow.index % 2 === 0 ? Theme.surface : Theme.surfaceSubtle

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 14
                            anchors.rightMargin: 14
                            spacing: 10

                            Text {
                                Layout.preferredWidth: 112
                                text: histRow.modelData.time
                                font.family: Theme.monoFamily
                                font.pixelSize: 12
                                color: Theme.textMuted
                            }

                            Text {
                                Layout.preferredWidth: 54
                                text: "INV-0" + histRow.modelData.ghId
                                font.family: Theme.monoFamily
                                font.pixelSize: 12
                                font.bold: true
                                color: Theme.text
                            }

                            Text {
                                Layout.preferredWidth: 74
                                text: histRow.modelData.type.toUpperCase()
                                font.family: Theme.fontFamily
                                font.pixelSize: 11
                                font.bold: true
                                color: histRow.modelData.severity === "crit" ? Theme.crit
                                       : (histRow.modelData.severity === "warn" ? Theme.warn
                                          : (histRow.modelData.severity === "sensor" ? Theme.sensor : Theme.primary))
                            }

                            Text {
                                Layout.fillWidth: true
                                text: histRow.modelData.desc
                                font.family: Theme.fontFamily
                                font.pixelSize: 12
                                color: Theme.textSecondary
                                elide: Text.ElideRight
                            }
                        }
                    }

                    ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
                }
            }
        }
    }

    // =========================================================================
    // DISEÑO OFICINA (1920x1080): 2 columnas a altura completa (Activas | Auditoría)
    // =========================================================================
    RowLayout {
        visible: !MockState.isCaseta
        anchors.fill: parent
        spacing: 14

        // Columna izquierda: Alarmas activas y pendientes de revisión
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 115
            color: Theme.surface
            border.color: Theme.border
            border.width: 1
            radius: Theme.radius

            ColumnLayout {
                anchors.fill: parent
                spacing: 0

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 50
                    color: Theme.surfaceSubtle

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 16
                        anchors.rightMargin: 14
                        spacing: 10

                        Text {
                            text: "ALARMAS ACTIVAS Y PENDIENTES DE REVISIÓN"
                            font.family: Theme.fontFamily
                            font.pixelSize: 14
                            font.bold: true
                            font.letterSpacing: 0.5
                            color: Theme.text
                        }

                        Item { Layout.fillWidth: true }

                        StatusBadge {
                            text: MockState.activeAlarms.length === 0
                                  ? "0 activas"
                                  : (MockState.activeAlarms.length + (MockState.activeAlarms.length === 1 ? " activa" : " activas"))
                            variant: MockState.activeAlarms.length === 0
                                     ? "ok"
                                     : (MockState.activeAlarms[0].severity === "crit" ? "crit"
                                        : (MockState.activeAlarms[0].severity === "sensor" ? "sensor" : "warn"))
                        }
                    }

                    Rectangle {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        height: 1
                        color: Theme.borderSubtle
                    }
                }

                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.margins: 14

                    EmptyAlarmsBox {
                        visible: MockState.activeAlarms.length === 0
                        anchors.fill: parent
                    }

                    ListView {
                        visible: MockState.activeAlarms.length > 0
                        anchors.fill: parent
                        clip: true
                        spacing: 10
                        model: MockState.activeAlarms

                        delegate: AlarmCard {
                            required property var modelData
                            alarmData: modelData
                        }

                        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
                    }
                }
            }
        }

        // Columna derecha: Histórico auditable filtrable
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 100
            color: Theme.surface
            border.color: Theme.border
            border.width: 1
            radius: Theme.radius

            ColumnLayout {
                anchors.fill: parent
                spacing: 0

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 50
                    color: Theme.surfaceSubtle

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 16
                        anchors.rightMargin: 14
                        spacing: 8

                        Text {
                            text: "HISTÓRICO AUDITABLE DE EVENTOS"
                            font.family: Theme.fontFamily
                            font.pixelSize: 14
                            font.bold: true
                            font.letterSpacing: 0.5
                            color: Theme.text
                        }

                        Item { Layout.fillWidth: true }

                        Text {
                            text: MockState.filteredAuditLog().length + " registros"
                            font.family: Theme.monoFamily
                            font.pixelSize: 12
                            color: Theme.textMuted
                        }
                    }

                    Rectangle {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        height: 1
                        color: Theme.borderSubtle
                    }
                }

                // Barra de filtros
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 44
                    color: Theme.surface

                    RowLayout {
                        anchors.left: parent.left
                        anchors.leftMargin: 14
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 6

                        FilterChip { filterKey: "all"; chipLabel: "Todos" }
                        FilterChip { filterKey: "alarms"; chipLabel: "Solo alarmas" }
                        FilterChip { filterKey: "1"; chipLabel: "Inv. 1" }
                        FilterChip { filterKey: "2"; chipLabel: "Inv. 2" }
                        FilterChip { filterKey: "3"; chipLabel: "Inv. 3" }
                    }

                    Rectangle {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        height: 1
                        color: Theme.borderSubtle
                    }
                }

                // Cabecera de tabla
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 30
                    color: Theme.surfaceSubtle

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 14
                        anchors.rightMargin: 14
                        spacing: 10

                        Text {
                            Layout.preferredWidth: 118
                            text: "HORA"
                            font.family: Theme.monoFamily
                            font.pixelSize: 11
                            font.bold: true
                            color: Theme.textMuted
                        }

                        Text {
                            Layout.preferredWidth: 56
                            text: "INV."
                            font.family: Theme.monoFamily
                            font.pixelSize: 11
                            font.bold: true
                            color: Theme.textMuted
                        }

                        Text {
                            Layout.preferredWidth: 80
                            text: "TIPO"
                            font.family: Theme.monoFamily
                            font.pixelSize: 11
                            font.bold: true
                            color: Theme.textMuted
                        }

                        Text {
                            Layout.fillWidth: true
                            text: "DESCRIPCIÓN DEL EVENTO"
                            font.family: Theme.monoFamily
                            font.pixelSize: 11
                            font.bold: true
                            color: Theme.textMuted
                        }
                    }

                    Rectangle {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        height: 1
                        color: Theme.border
                    }
                }

                // Filas del histórico
                ListView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    model: MockState.filteredAuditLog()

                    delegate: Rectangle {
                        id: auditRow
                        required property var modelData
                        required property int index
                        width: ListView.view ? ListView.view.width : 400
                        implicitHeight: Math.max(38, descTxt.implicitHeight + 16)
                        color: auditRow.index % 2 === 0 ? Theme.surface : Theme.surfaceSubtle

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 14
                            anchors.rightMargin: 14
                            spacing: 10

                            Text {
                                Layout.preferredWidth: 118
                                text: auditRow.modelData.time
                                font.family: Theme.monoFamily
                                font.pixelSize: 12
                                color: Theme.textMuted
                            }

                            Text {
                                Layout.preferredWidth: 56
                                text: "INV-0" + auditRow.modelData.ghId
                                font.family: Theme.monoFamily
                                font.pixelSize: 12
                                font.bold: true
                                color: Theme.text
                            }

                            Text {
                                Layout.preferredWidth: 80
                                text: auditRow.modelData.type.toUpperCase()
                                font.family: Theme.fontFamily
                                font.pixelSize: 11
                                font.bold: true
                                color: auditRow.modelData.severity === "crit" ? Theme.crit
                                       : (auditRow.modelData.severity === "warn" ? Theme.warn
                                          : (auditRow.modelData.severity === "sensor" ? Theme.sensor : Theme.primary))
                            }

                            Text {
                                id: descTxt
                                Layout.fillWidth: true
                                text: auditRow.modelData.desc
                                font.family: Theme.fontFamily
                                font.pixelSize: 13
                                color: Theme.textSecondary
                                wrapMode: Text.WordWrap
                            }
                        }

                        Rectangle {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            height: 1
                            color: Theme.borderSubtle
                        }
                    }

                    ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
                }
            }
        }
    }
}
