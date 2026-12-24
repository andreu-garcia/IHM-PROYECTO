pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../theme"
import "../state"
import "../components"

// C-01: Vista de Supervisión General (Nivel 1: Resumen modular bajo pestañas consistentes)
// - Consistencia interna: misma barra GreenhouseTabs que Riego/Programación y Tendencias.
// - Caseta (1024x600): 3 tarjetas minimalistas de selección -> pulsar abre el detalle individual (C-02).
// - Oficina (1920x1080): 3 KPIs sin duplicados + 3 tarjetas aligeradas + Dock inferior modular (1 submódulo a la vez).
ColumnLayout {
    id: supView
    spacing: 0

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
                    parts.push(cy.start + " (" + cy.duration + "m)")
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

    // Barra superior de pestañas consistente (Resumen | Inv. 1 | Inv. 2 | Inv. 3)
    GreenhouseTabs {
        selectedId: 0
        showOverviewTab: true
        overviewLabel: "Resumen"
        onTabSelected: function(tabId) {
            if (tabId > 0) MockState.navigate("c02", tabId)
        }
    }

    // Cuerpo de carpeta (Región Común)
    Rectangle {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.topMargin: -2
        color: Theme.surface
        border.color: Theme.borderStrong
        border.width: 1
        radius: Theme.radius

        // =====================================================================
        // CASETA (1024x600): 3 tarjetas minimalistas de selección
        // =====================================================================
        RowLayout {
            visible: MockState.isCaseta
            anchors.fill: parent
            anchors.margins: MockState.activeAlarms.length > 0 ? 10 : 12
            spacing: 12

            Repeater {
                model: MockState.revision >= 0 ? MockState.greenhouses : []

                delegate: GreenhouseCardCaseta {
                    id: casDelegate
                    required property var modelData
                    gh: casDelegate.modelData
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                }
            }
        }

        // =====================================================================
        // OFICINA (1920x1080): 3 KPIs esenciales + 3 tarjetas aligeradas + 1 submódulo dock
        // =====================================================================
        ColumnLayout {
            visible: !MockState.isCaseta
            anchors.fill: parent
            anchors.margins: 14
            spacing: 12

            // Franja ejecutiva compacta (3 indicadores esenciales; sin duplicar clima exterior de TopBar)
            RowLayout {
                Layout.fillWidth: true
                Layout.preferredHeight: 56
                spacing: 12

                component KpiStripItem: Rectangle {
                    id: kpi
                    property string iconName: ""
                    property color accentColor: Theme.primary
                    property string labelText: ""
                    property string valueText: ""
                    property color valueColor: Theme.text

                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    color: Theme.surfaceSubtle
                    border.color: Theme.border
                    border.width: 1
                    radius: Theme.radiusSm

                    Rectangle {
                        anchors.left: parent.left
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        width: 4
                        color: kpi.accentColor
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 14
                        anchors.rightMargin: 12
                        spacing: 10

                        AppIcon {
                            name: kpi.iconName
                            size: 20
                            color: kpi.accentColor
                        }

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
                                font.pixelSize: 15
                                font.bold: true
                                color: kpi.valueColor
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                        }
                    }
                }

                KpiStripItem {
                    iconName: MockState.activeAlarms.length > 0 ? "alert" : "check"
                    accentColor: MockState.activeAlarms.length > 0 ? Theme.crit : Theme.ok
                    labelText: "ESTADO GLOBAL"
                    valueText: MockState.activeAlarms.length > 0
                               ? (MockState.activeAlarms.length + (MockState.activeAlarms.length === 1 ? " alarma activa" : " alarmas activas"))
                               : "3 / 3 Operativos"
                    valueColor: MockState.activeAlarms.length > 0 ? Theme.crit : Theme.ok
                }

                KpiStripItem {
                    iconName: "soil"
                    accentColor: Theme.primary
                    labelText: "SUELO MEDIO · RIEGO"
                    valueText: MockState.avgSoilHumidity() + "% · " + MockState.totalCyclesCount() + " ciclos hoy"
                }

                KpiStripItem {
                    iconName: MockState.manualActuatorCount > 0 ? "hand" : "auto"
                    accentColor: MockState.manualActuatorCount > 0 ? Theme.manual : Theme.primary
                    labelText: "MODO DE CONTROL"
                    valueText: MockState.manualActuatorCount > 0
                               ? (MockState.manualActuatorCount + " en Manual")
                               : "100% Automático"
                    valueColor: MockState.manualActuatorCount > 0 ? Theme.manual : Theme.text
                }
            }

            // Fila central: 3 tarjetas aligeradas (altura garantizada sin recorte)
            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: !MockState.supervisionDockExpanded
                Layout.preferredHeight: 292
                Layout.minimumHeight: 292
                spacing: 12

                Repeater {
                    model: MockState.revision >= 0 ? MockState.greenhouses : []

                    delegate: GreenhouseCardOficina {
                        id: ofDelegate
                        required property var modelData
                        gh: ofDelegate.modelData
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                    }
                }
            }

            // Dock inferior MODULAR: un solo submódulo visible a la vez (Riego | Actividad) y plegable
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: MockState.supervisionDockExpanded
                Layout.preferredHeight: MockState.supervisionDockExpanded ? 180 : 46
                Layout.minimumHeight: MockState.supervisionDockExpanded ? 120 : 46
                color: Theme.surfaceSubtle
                border.color: Theme.border
                border.width: 1
                radius: Theme.radiusSm
                clip: true

                ColumnLayout {
                    anchors.fill: parent
                    spacing: 0

                    // Cabecera del dock con selector de submódulo
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 46
                        color: Theme.surfaceSubtle

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            spacing: 10

                            SubTabBar {
                                buttonHeight: 30
                                currentKey: MockState.supervisionDockTab
                                tabs: [
                                    { key: "irrigation", label: "Riego vigente", icon: "droplet" },
                                    { key: "activity",   label: "Actividad reciente", icon: "list" }
                                ]
                                onTabActivated: function(k) {
                                    MockState.supervisionDockTab = k
                                    MockState.supervisionDockExpanded = true
                                }
                            }

                            Item { Layout.fillWidth: true }

                            Button {
                                id: dockOpenFullBtn
                                implicitHeight: 30
                                leftPadding: 10
                                rightPadding: 10
                                onClicked: {
                                    if (MockState.supervisionDockTab === "irrigation") {
                                        MockState.navigate("c05", 1)
                                    } else {
                                        MockState.alarmsSubTab = "history"
                                        MockState.navigate("c03")
                                    }
                                }
                                background: Rectangle {
                                    radius: Theme.radiusSm
                                    color: dockOpenFullBtn.down ? Theme.surfaceRecessed : Theme.surface
                                    border.color: Theme.borderStrong
                                    border.width: 1
                                }
                                contentItem: ButtonLabel {
                                    trailingIconName: "arrow-right"
                                    text: MockState.supervisionDockTab === "irrigation" ? "Programación" : "Auditoría"
                                    fontSize: 11
                                    iconSize: 13
                                    spacing: 5
                                    color: Theme.text
                                    iconColor: Theme.textSecondary
                                }
                            }

                            Button {
                                id: collapseDockBtn
                                implicitHeight: 30
                                implicitWidth: 32
                                onClicked: MockState.supervisionDockExpanded = !MockState.supervisionDockExpanded
                                background: Rectangle {
                                    radius: Theme.radiusSm
                                    color: collapseDockBtn.down ? Theme.surfaceRecessed : Theme.surface
                                    border.color: Theme.border
                                    border.width: 1
                                }
                                contentItem: AppIcon {
                                    anchors.centerIn: parent
                                    name: MockState.supervisionDockExpanded ? "chevron-down" : "chevron-up"
                                    size: 16
                                    color: Theme.textSecondary
                                }
                            }
                        }

                        Rectangle {
                            visible: MockState.supervisionDockExpanded
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            height: 1
                            color: Theme.borderSubtle
                        }
                    }

                    // Contenido del submódulo seleccionado
                    Item {
                        visible: MockState.supervisionDockExpanded
                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        // Submódulo 1: Programación vigente (6 sectores en 2 columnas compactas)
                        ListView {
                            visible: MockState.supervisionDockTab === "irrigation"
                            anchors.fill: parent
                            clip: true
                            model: MockState.revision >= 0 ? supView.scheduleRows() : []

                            delegate: Rectangle {
                                id: scRow
                                required property var modelData
                                required property int index
                                width: ListView.view ? ListView.view.width : 500
                                height: 30
                                color: scRow.index % 2 === 0 ? Theme.surface : Theme.surfaceSubtle

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 12
                                    anchors.rightMargin: 12
                                    spacing: 10

                                    Text {
                                        Layout.preferredWidth: 110
                                        text: scRow.modelData.sectorLabel
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 12
                                        font.bold: true
                                        color: Theme.text
                                    }
                                    Row {
                                        Layout.preferredWidth: 58
                                        spacing: 4
                                        AppIcon { name: "soil"; size: 13; color: Theme.primary; anchors.verticalCenter: parent.verticalCenter }
                                        Text {
                                            text: scRow.modelData.soil + "%"
                                            font.family: Theme.monoFamily
                                            font.pixelSize: 12
                                            font.bold: true
                                            color: scRow.modelData.soil < 56 ? Theme.warn : Theme.text
                                            anchors.verticalCenter: parent.verticalCenter
                                        }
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

                        // Submódulo 2: Actividad reciente
                        ListView {
                            visible: MockState.supervisionDockTab === "activity"
                            anchors.fill: parent
                            clip: true
                            model: MockState.auditLog.slice(0, 8)

                            delegate: Rectangle {
                                id: evRow
                                required property var modelData
                                required property int index
                                width: ListView.view ? ListView.view.width : 500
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
                                        Layout.preferredWidth: 48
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
            }
        }
    }
}
