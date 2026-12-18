pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../theme"
import "../state"
import "../components"

// C-01: Vista de Supervisión General
// - Caseta (1024x600): 3 tarjetas en paralelo con control climático integrado.
// - Oficina (1920x1080): KPIs superiores + 3 tarjetas técnicas + Dock inferior a altura completa.
Item {
    id: supView

    function scheduleRows() {
        var rows = []
        var list = MockState.greenhouses
        for (var i = 0; i < list.length; ++i) {
            var g = list[i]
            for (var j = 0; j < g.sectors.length; ++j) {
                var sec = g.sectors[j]
                var parts = []
                for (var c = 0; c < sec.cycles.length; ++c) {
                    var cy = sec.cycles[c]
                    parts.push(cy.start + " (" + cy.duration + "m, <" + cy.maxHum + "%)")
                }
                rows.push({
                    ghId: g.id,
                    sectorLabel: "Inv. " + g.id + " · " + sec.id,
                    soil: sec.soilHumidity,
                    cyclesText: parts.length > 0 ? parts.join(" · ") : "Sin ciclos",
                    paused: sec.programPaused
                })
            }
        }
        return rows
    }

    // =========================================================================
    // CASETA (1024x600): 3 tarjetas a altura completa
    // =========================================================================
    RowLayout {
        visible: MockState.isCaseta
        anchors.fill: parent
        spacing: 10

        Repeater {
            model: MockState.greenhouses

            delegate: GreenhouseCardCaseta {
                id: casDelegate
                required property var modelData
                gh: casDelegate.modelData
                Layout.fillWidth: true
                Layout.fillHeight: true
            }
        }
    }

    // =========================================================================
    // OFICINA (1920x1080): KPIs + 3 tarjetas + Dock inferior a altura completa
    // =========================================================================
    ColumnLayout {
        visible: !MockState.isCaseta
        anchors.fill: parent
        spacing: 12

        // Franja superior de 4 KPIs
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 74
            spacing: 12

            component KpiCard: Rectangle {
                id: kpi
                property string labelText: ""
                property string valueText: ""
                property string subText: ""
                property color valueColor: Theme.text
                property string badgeText: ""
                property string badgeVariant: "neutral"

                Layout.fillWidth: true
                Layout.fillHeight: true
                color: Theme.surface
                border.color: Theme.border
                border.width: 1
                radius: Theme.radius

                Rectangle {
                    anchors.left: parent.left
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    width: 4
                    color: Theme.primary
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.rightMargin: 12
                    spacing: 8

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 1

                        Text {
                            text: kpi.labelText
                            font.family: Theme.fontFamily
                            font.pixelSize: 10
                            font.bold: true
                            font.letterSpacing: 0.4
                            color: Theme.textMuted
                        }

                        Text {
                            text: kpi.valueText
                            font.family: Theme.monoFamily
                            font.pixelSize: 17
                            font.bold: true
                            color: kpi.valueColor
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }

                        Text {
                            text: kpi.subText
                            font.family: Theme.fontFamily
                            font.pixelSize: 11
                            color: Theme.textMuted
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                    }

                    StatusBadge {
                        visible: kpi.badgeText.length > 0
                        text: kpi.badgeText
                        variant: kpi.badgeVariant
                        showDot: false
                    }
                }
            }

            KpiCard {
                labelText: "ESTADO DE LA EXPLOTACIÓN"
                valueText: MockState.activeAlarms.length > 0
                           ? (MockState.activeAlarms.length + (MockState.activeAlarms.length === 1 ? " alarma activa" : " alarmas activas"))
                           : "3 / 3 Operativos"
                valueColor: MockState.activeAlarms.length > 0 ? Theme.crit : Theme.ok
                subText: "Tomate (Inv. 1–2) · Pimiento (Inv. 3)"
                badgeText: MockState.activeAlarms.length > 0 ? "Atención" : "Normal"
                badgeVariant: MockState.activeAlarms.length > 0 ? "crit" : "ok"
            }

            KpiCard {
                labelText: "CLIMA EXTERIOR"
                valueText: MockState.exteriorTemp.toFixed(1) + " °C · " + MockState.exteriorHumidity + "%"
                subText: "Radiación solar: " + MockState.exteriorRadiation + " W/m²"
                badgeText: "Referencia"
                badgeVariant: "neutral"
            }

            KpiCard {
                labelText: "RIEGO Y HUMEDAD DEL SUELO"
                valueText: MockState.avgSoilHumidity() + " % media"
                subText: "6 sectores · " + MockState.totalCyclesCount() + " ciclos hoy"
                badgeText: "6 sectores"
                badgeVariant: "ok"
            }

            KpiCard {
                labelText: "CONTROL DE ACTUADORES"
                valueText: MockState.manualActuatorCount > 0
                           ? (MockState.manualActuatorCount + " en Manual")
                           : "100% Automático"
                valueColor: MockState.manualActuatorCount > 0 ? Theme.manual : Theme.text
                subText: MockState.manualActuatorCount > 0 ? "Requiere seguimiento" : "Sin anulaciones manuales"
                badgeText: MockState.manualActuatorCount > 0 ? "Manual" : "Auto"
                badgeVariant: MockState.manualActuatorCount > 0 ? "manual" : "neutral"
            }
        }

        // Fila central: 3 tarjetas técnicas de invernaderos
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 370
            spacing: 12

            Repeater {
                model: MockState.greenhouses

                delegate: GreenhouseCardOficina {
                    id: ofDelegate
                    required property var modelData
                    gh: ofDelegate.modelData
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                }
            }
        }

        // Dock inferior que llena hasta el borde inferior de Oficina
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 160
            spacing: 12

            // Panel izquierdo: Actividad reciente
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: 135
                color: Theme.surface
                border.color: Theme.border
                border.width: 1
                radius: Theme.radius

                ColumnLayout {
                    anchors.fill: parent
                    spacing: 0

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 40
                        color: Theme.surfaceSubtle

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 10
                            Text {
                                text: "ACTIVIDAD E INCIDENCIAS RECIENTES"
                                font.family: Theme.fontFamily
                                font.pixelSize: 12
                                font.bold: true
                                font.letterSpacing: 0.4
                                color: Theme.text
                            }
                            Item { Layout.fillWidth: true }
                            Button {
                                id: auditLinkBtn
                                Layout.preferredHeight: 26
                                leftPadding: 10
                                rightPadding: 10
                                onClicked: MockState.navigate("c03")
                                background: Rectangle {
                                    radius: Theme.radiusSm
                                    color: auditLinkBtn.down ? Theme.surfaceRecessed : Theme.surface
                                    border.color: Theme.borderStrong
                                    border.width: 1
                                }
                                contentItem: Text {
                                    text: "Ver auditoría completa"
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 11
                                    font.bold: true
                                    color: Theme.text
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

                    ListView {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        model: MockState.auditLog.slice(0, 10)

                        delegate: Rectangle {
                            id: evRow
                            required property var modelData
                            required property int index
                            width: ListView.view ? ListView.view.width : 400
                            height: 30
                            color: evRow.index % 2 === 0 ? Theme.surface : Theme.surfaceSubtle

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 12
                                anchors.rightMargin: 12
                                spacing: 10

                                Text {
                                    Layout.preferredWidth: 104
                                    text: evRow.modelData.time
                                    font.family: Theme.monoFamily
                                    font.pixelSize: 11
                                    color: Theme.textMuted
                                }
                                Text {
                                    Layout.preferredWidth: 46
                                    text: "Inv. " + evRow.modelData.ghId
                                    font.family: Theme.monoFamily
                                    font.pixelSize: 11
                                    font.bold: true
                                    color: Theme.text
                                }
                                Text {
                                    Layout.preferredWidth: 74
                                    text: evRow.modelData.type.toUpperCase()
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 10
                                    font.bold: true
                                    color: evRow.modelData.severity === "crit" ? Theme.crit
                                           : (evRow.modelData.severity === "warn" ? Theme.warn
                                              : (evRow.modelData.severity === "sensor" ? Theme.sensor : Theme.primary))
                                }
                                Text {
                                    Layout.fillWidth: true
                                    text: evRow.modelData.desc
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

            // Panel derecho: Programación vigente de los 6 sectores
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
                        Layout.preferredHeight: 40
                        color: Theme.surfaceSubtle

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 10
                            Text {
                                text: "PROGRAMACIÓN DE RIEGO VIGENTE (6 SECTORES)"
                                font.family: Theme.fontFamily
                                font.pixelSize: 12
                                font.bold: true
                                font.letterSpacing: 0.4
                                color: Theme.text
                            }
                            Item { Layout.fillWidth: true }
                            Button {
                                id: editProgBtn
                                Layout.preferredHeight: 26
                                leftPadding: 10
                                rightPadding: 10
                                onClicked: MockState.navigate("c05", 1)
                                background: Rectangle {
                                    radius: Theme.radiusSm
                                    color: editProgBtn.down ? Theme.primaryHover : Theme.primary
                                }
                                contentItem: Text {
                                    text: "Editar programas"
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 11
                                    font.bold: true
                                    color: "#ffffff"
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

                    ListView {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        model: MockState.revision >= 0 ? supView.scheduleRows() : []

                        delegate: Rectangle {
                            id: scRow
                            required property var modelData
                            required property int index
                            width: ListView.view ? ListView.view.width : 350
                            height: 30
                            color: scRow.index % 2 === 0 ? Theme.surface : Theme.surfaceSubtle

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 12
                                anchors.rightMargin: 12
                                spacing: 8

                                Text {
                                    Layout.preferredWidth: 96
                                    text: scRow.modelData.sectorLabel
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 12
                                    font.bold: true
                                    color: Theme.text
                                }
                                Text {
                                    Layout.preferredWidth: 38
                                    text: scRow.modelData.soil + "%"
                                    font.family: Theme.monoFamily
                                    font.pixelSize: 12
                                    font.bold: true
                                    color: scRow.modelData.soil < 56 ? Theme.warn : Theme.text
                                }
                                Text {
                                    Layout.fillWidth: true
                                    text: scRow.modelData.cyclesText
                                    font.family: Theme.monoFamily
                                    font.pixelSize: 11
                                    color: Theme.textSecondary
                                    elide: Text.ElideRight
                                }
                                StatusBadge {
                                    text: scRow.modelData.paused ? "Pausado" : "Activo"
                                    variant: scRow.modelData.paused ? "warn" : "ok"
                                    showDot: false
                                }
                            }
                        }

                        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
                    }
                }
            }
        }
    }
}
