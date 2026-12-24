pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../theme"
import "../state"
import "../components"

// C-03: Vista modular de Alarmas e Histórico Auditable
// Usa SubTabBar ([ Activas | Histórico ]) en ambas plataformas para evitar sobrecarga visual y dar foco total.
Rectangle {
    id: alarmsView
    color: Theme.surface
    border.color: Theme.borderStrong
    border.width: 1
    radius: Theme.radius

    readonly property var filteredLogs: MockState.auditLog.length >= 0
                                        ? (MockState.isCaseta ? MockState.auditLog.slice(0, 12) : MockState.filteredAuditLog())
                                        : []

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

    function severityIcon(sev) {
        if (sev === "crit") return "alert"
        if (sev === "warn") return "warn"
        if (sev === "sensor") return "sensor-off"
        return "check"
    }

    function stateLabel(st) {
        if (st === "activa_no_reconocida") return "Sin reconocer"
        if (st === "prealerta_activa") return "Pre-alerta"
        if (st === "activa_reconocida") return "Reconocida"
        if (st === "resuelta_no_reconocida") return "Revisar"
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
        if (!alarm) return "Ir"
        var isIrr = alarm.code.indexOf("bomba") === 0 || alarm.code.indexOf("agua") === 0
        if (MockState.isCaseta && isIrr) return "Riego Inv. " + alarm.ghId
        return "Inv. " + alarm.ghId
    }

    // Tarjeta limpia de alarma activa / pendiente
    component AlarmCard: Rectangle {
        id: card
        required property var alarmData

        readonly property bool isResolvedUnacked: alarmData.state === "resuelta_no_reconocida"
        readonly property bool canAck: alarmData.state !== "activa_reconocida"

        width: ListView.view ? ListView.view.width : 400
        implicitHeight: cardRow.implicitHeight + (MockState.isCaseta ? 22 : 20)
        color: Theme.surface
        border.color: alarmsView.severityBorder(card.alarmData.severity)
        border.width: 1
        radius: Theme.radius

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
            anchors.topMargin: 10
            anchors.bottomMargin: 10
            spacing: 12

            Rectangle {
                Layout.preferredWidth: 38
                Layout.preferredHeight: 38
                Layout.alignment: Qt.AlignVCenter
                radius: Theme.radiusSm
                color: alarmsView.severityBg(card.alarmData.severity)
                border.color: alarmsView.severityBorder(card.alarmData.severity)
                border.width: 1

                AppIcon {
                    anchors.centerIn: parent
                    name: alarmsView.severityIcon(card.alarmData.severity)
                    size: 20
                    color: alarmsView.severityColor(card.alarmData.severity)
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4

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
                        text: "· " + card.alarmData.ghName
                        font.family: Theme.fontFamily
                        font.pixelSize: 13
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

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Rectangle {
                        color: alarmsView.severityBg(card.alarmData.severity)
                        border.color: alarmsView.severityBorder(card.alarmData.severity)
                        border.width: 1
                        radius: 2
                        implicitHeight: 22
                        implicitWidth: valTxt.implicitWidth + 10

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
                        font.pixelSize: 12
                        color: Theme.textSecondary
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }
                }

                RowLayout {
                    visible: !MockState.isCaseta
                    spacing: 12

                    Row {
                        spacing: 4
                        AppIcon { name: "clock"; size: 12; color: Theme.textMuted; anchors.verticalCenter: parent.verticalCenter }
                        Text {
                            text: card.alarmData.startTime
                            font.family: Theme.monoFamily
                            font.pixelSize: 11
                            color: Theme.textMuted
                            anchors.verticalCenter: parent.verticalCenter
                        }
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

            RowLayout {
                Layout.alignment: Qt.AlignVCenter
                spacing: 8

                Button {
                    id: cardAckBtn
                    visible: card.canAck
                    implicitHeight: MockState.isCaseta ? Theme.touchMin : 38
                    leftPadding: 13
                    rightPadding: 13
                    onClicked: MockState.acknowledgeAlarm(card.alarmData.code)

                    background: Rectangle {
                        radius: Theme.radiusSm
                        color: cardAckBtn.down ? Theme.surfaceRecessed : Theme.surfaceSubtle
                        border.color: Theme.borderStrong
                        border.width: 2
                    }

                    contentItem: ButtonLabel {
                        iconName: card.isResolvedUnacked ? "check" : "bell-off"
                        iconSize: 15
                        text: card.isResolvedUnacked ? "Revisada" : "Silenciar"
                        fontSize: 13
                        color: Theme.text
                    }
                }

                Button {
                    id: cardJumpBtn
                    implicitHeight: MockState.isCaseta ? Theme.touchMin : 38
                    leftPadding: 13
                    rightPadding: 13
                    onClicked: MockState.jumpToAlarmControl(card.alarmData)

                    background: Rectangle {
                        radius: Theme.radiusSm
                        color: cardJumpBtn.down ? Theme.primaryHover : Theme.primary
                        border.color: Theme.primaryHover
                        border.width: 2
                    }

                    contentItem: ButtonLabel {
                        trailingIconName: "arrow-right"
                        iconSize: 15
                        text: alarmsView.jumpText(card.alarmData)
                        fontSize: 13
                        color: "#ffffff"
                    }
                }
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

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // Cabecera unificada con SubTabBar ([ Activas | Histórico ])
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: MockState.isCaseta ? 60 : 54
            color: Theme.surfaceSubtle

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 14
                anchors.rightMargin: 14
                spacing: 12

                SubTabBar {
                    currentKey: MockState.alarmsSubTab
                    buttonHeight: MockState.isCaseta ? 42 : 34
                    tabs: [
                        {
                            key: "active",
                            label: "Activas",
                            icon: "bell",
                            badgeCount: MockState.activeAlarms.length,
                            badgeVariant: MockState.activeAlarms.length === 0
                                          ? "neutral"
                                          : MockState.activeAlarms[0].severity
                        },
                        {
                            key: "history",
                            label: MockState.isCaseta ? "Historial" : "Histórico auditable",
                            icon: "list",
                            badgeCount: MockState.auditLog.length,
                            badgeVariant: "neutral"
                        }
                    ]
                    onTabActivated: function(k) { MockState.alarmsSubTab = k }
                }

                Item { Layout.fillWidth: true }

                StatusBadge {
                    text: MockState.activeAlarms.length === 0 ? "Sin alarmas" : (MockState.activeAlarms.length + " activas")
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

        // =====================================================================
        // SUBMÓDULO 1: ALARMAS ACTIVAS (100% foco sin ruido del historial)
        // =====================================================================
        Item {
            visible: MockState.alarmsSubTab === "active"
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.margins: 14

            // Estado vacío limpio
            Rectangle {
                visible: MockState.activeAlarms.length === 0
                anchors.fill: parent
                color: Theme.surfaceSubtle
                border.color: Theme.okBorder
                border.width: 1
                radius: Theme.radius

                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 8
                    width: Math.min(420, parent.width - 32)

                    AppIcon {
                        Layout.alignment: Qt.AlignHCenter
                        name: "check"
                        size: 40
                        color: Theme.ok
                        strokeWidth: 2.2
                    }

                    Text {
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        text: "Sin alarmas activas"
                        font.family: Theme.fontFamily
                        font.pixelSize: 18
                        font.bold: true
                        color: Theme.ok
                    }

                    Text {
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.WordWrap
                        text: "Los 3 invernaderos operan dentro de rango."
                        font.family: Theme.fontFamily
                        font.pixelSize: 13
                        color: Theme.textSecondary
                    }
                }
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

        // =====================================================================
        // SUBMÓDULO 2: HISTÓRICO AUDITABLE (a ancho completo, con filtros en Oficina)
        // =====================================================================
        ColumnLayout {
            visible: MockState.alarmsSubTab === "history"
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 0

            // Barra de filtros (Oficina)
            Rectangle {
                visible: !MockState.isCaseta
                Layout.fillWidth: true
                Layout.preferredHeight: 46
                color: Theme.surface

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.rightMargin: 14
                    spacing: 6

                    FilterChip { filterKey: "all"; chipLabel: "Todos" }
                    FilterChip { filterKey: "alarms"; chipLabel: "Solo alarmas" }
                    FilterChip { filterKey: "1"; chipLabel: "Inv. 1" }
                    FilterChip { filterKey: "2"; chipLabel: "Inv. 2" }
                    FilterChip { filterKey: "3"; chipLabel: "Inv. 3" }

                    Item { Layout.fillWidth: true }

                    Text {
                        text: alarmsView.filteredLogs.length + " registros"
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

            // Cabecera de tabla
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 32
                color: Theme.surfaceSubtle

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.rightMargin: 14
                    spacing: 10

                    Text { Layout.preferredWidth: 118; text: "HORA"; font.family: Theme.monoFamily; font.pixelSize: 11; font.bold: true; color: Theme.textMuted }
                    Text { Layout.preferredWidth: 58; text: "INV."; font.family: Theme.monoFamily; font.pixelSize: 11; font.bold: true; color: Theme.textMuted }
                    Text { Layout.preferredWidth: 82; text: "TIPO"; font.family: Theme.monoFamily; font.pixelSize: 11; font.bold: true; color: Theme.textMuted }
                    Text { Layout.fillWidth: true; text: "EVENTO"; font.family: Theme.monoFamily; font.pixelSize: 11; font.bold: true; color: Theme.textMuted }
                }

                Rectangle {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    height: 1
                    color: Theme.border
                }
            }

            ListView {
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                model: alarmsView.filteredLogs

                delegate: Rectangle {
                    id: auditRow
                    required property var modelData
                    required property int index
                    width: ListView.view ? ListView.view.width : 500
                    implicitHeight: Math.max(38, descTxt.implicitHeight + 14)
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
                            Layout.preferredWidth: 58
                            text: "INV-0" + auditRow.modelData.ghId
                            font.family: Theme.monoFamily
                            font.pixelSize: 12
                            font.bold: true
                            color: Theme.text
                        }

                        Text {
                            Layout.preferredWidth: 82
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
