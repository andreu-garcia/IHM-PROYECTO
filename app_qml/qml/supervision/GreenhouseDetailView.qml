pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../theme"
import "../state"
import "../components"
import "../trends"
import "../programming"

// C-02: Vista de Detalle Individual (Nivel 2 bajo GreenhouseTabs)
// - Caseta (1024x600): delega en GreenhouseDetailCaseta (1 invernadero a pantalla completa con botones >= 48px).
// - Oficina (1920x1080): sensores + riego rápido | submódulos Actuadores / Actividad (sin saturación).
ColumnLayout {
    id: detailView
    spacing: 0

    readonly property var gh: MockState.revision >= 0 ? MockState.getGh(MockState.selectedGhId) : MockState.greenhouses[0]
    readonly property var statusInfo: MockState.getGhStatus(gh)
    readonly property var ghLogs: MockState.auditLog.length >= 0 ? MockState.logsForGh(gh.id) : []

    // Mismas pestañas consistentes (Resumen | Inv. 1 | Inv. 2 | Inv. 3)
    GreenhouseTabs {
        selectedId: detailView.gh.id
        showOverviewTab: true
        overviewLabel: "Resumen"
        onTabSelected: function(tabId) {
            if (tabId === 0) MockState.navigate("c01")
            else MockState.navigate("c02", tabId)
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
        // CASETA (1024x600): Detalle modular de un solo invernadero
        // =====================================================================
        GreenhouseDetailCaseta {
            visible: MockState.isCaseta
            anchors.fill: parent
            anchors.margins: MockState.activeAlarms.length > 0 ? 10 : 12
            gh: detailView.gh
        }

        // =====================================================================
        // OFICINA (1920x1080): Detalle limpio con submódulos Actuadores | Actividad
        // =====================================================================
        ColumnLayout {
            visible: !MockState.isCaseta
            anchors.fill: parent
            anchors.margins: 14
            spacing: 10

            // Franja compacta de seguridad remota (RNF-04) + accesos rápidos
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 40
                radius: Theme.radiusSm
                color: Theme.primarySoft
                border.color: Theme.primaryBorder
                border.width: 1

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 8
                    spacing: 8

                    AppIcon { name: "shield"; size: 17; color: Theme.primary }

                    Text {
                        text: "Control remoto: los cambios requieren confirmación."
                        font.family: Theme.fontFamily
                        font.pixelSize: 12
                        font.bold: true
                        color: Theme.primaryHover
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }

                    StatusBadge {
                        text: detailView.gh.crop + " · " + detailView.statusInfo.text
                        variant: detailView.statusInfo.variant
                    }

                    Button {
                        id: toTrendsBtn
                        implicitHeight: 28
                        leftPadding: 10
                        rightPadding: 10
                        onClicked: MockState.navigate("c04", detailView.gh.id)
                        background: Rectangle {
                            radius: Theme.radiusSm
                            color: toTrendsBtn.down ? Theme.surfaceRecessed : Theme.surface
                            border.color: Theme.borderStrong
                            border.width: 1
                        }
                        contentItem: ButtonLabel {
                            iconName: "chart"
                            iconSize: 14
                            text: "Tendencias"
                            fontSize: 11
                            spacing: 5
                            color: Theme.text
                        }
                    }

                    Button {
                        id: toProgBtn
                        implicitHeight: 28
                        leftPadding: 10
                        rightPadding: 10
                        onClicked: MockState.navigate("c05", detailView.gh.id)
                        background: Rectangle {
                            radius: Theme.radiusSm
                            color: toProgBtn.down ? Theme.surfaceRecessed : Theme.surface
                            border.color: Theme.borderStrong
                            border.width: 1
                        }
                        contentItem: ButtonLabel {
                            iconName: "calendar"
                            iconSize: 14
                            text: "Programar"
                            fontSize: 11
                            spacing: 5
                            color: Theme.text
                        }
                    }
                }
            }

            // Cuerpo en 2 columnas equilibradas
            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 12

                // Columna izquierda (~42%): Sensores esenciales + Riego por sector
                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.preferredWidth: 92
                    color: Theme.surfaceSubtle
                    border.color: Theme.border
                    border.width: 1
                    radius: Theme.radiusSm

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 10

                        RowLayout {
                            spacing: 6
                            AppIcon { name: "thermometer"; size: 16; color: Theme.primary }
                            Text {
                                text: "SENSORES"
                                font.family: Theme.fontFamily
                                font.pixelSize: 12
                                font.bold: true
                                font.letterSpacing: 0.4
                                color: Theme.text
                            }
                        }

                        GridLayout {
                            Layout.fillWidth: true
                            columns: 2
                            columnSpacing: 8
                            rowSpacing: 8

                            // Temperatura
                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 74
                                radius: Theme.radiusSm
                                color: detailView.gh.tempValid ? Theme.surface : Theme.sensorBg
                                border.color: detailView.gh.tempValid ? Theme.borderSubtle : Theme.sensorBorder
                                border.width: 1

                                ColumnLayout {
                                    anchors.fill: parent
                                    anchors.margins: 9
                                    spacing: 2
                                    RowLayout {
                                        spacing: 5
                                        AppIcon { name: detailView.gh.tempValid ? "thermometer" : "sensor-off"; size: 14; color: detailView.gh.tempValid ? Theme.primary : Theme.sensor }
                                        Text {
                                            text: detailView.gh.tempValid ? "TEMPERATURA" : "SIN DATOS"
                                            font.family: Theme.fontFamily
                                            font.pixelSize: 10
                                            font.bold: true
                                            color: detailView.gh.tempValid ? Theme.textMuted : Theme.sensor
                                        }
                                    }
                                    Text {
                                        text: detailView.gh.tempValid ? (detailView.gh.temp.toFixed(1) + " °C") : "Sin lectura"
                                        font.family: Theme.monoFamily
                                        font.pixelSize: detailView.gh.tempValid ? 20 : 14
                                        font.bold: true
                                        color: detailView.gh.tempValid ? Theme.text : Theme.sensor
                                    }
                                    Text {
                                        text: detailView.gh.tempValid
                                              ? ("Rango " + detailView.gh.setpoints.minHeat + "–" + detailView.gh.setpoints.ventOpen + " °C")
                                              : ("Últ.: " + detailView.gh.lastValidTemp.toFixed(1) + " °C (" + detailView.gh.lastValidTime + ")")
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 10
                                        color: Theme.textMuted
                                    }
                                }
                            }

                            // Humedad aire
                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 74
                                radius: Theme.radiusSm
                                color: Theme.surface
                                border.color: Theme.borderSubtle
                                border.width: 1

                                ColumnLayout {
                                    anchors.fill: parent
                                    anchors.margins: 9
                                    spacing: 2
                                    RowLayout {
                                        spacing: 5
                                        AppIcon { name: "droplet"; size: 14; color: Theme.activeEq }
                                        Text { text: "AIRE"; font.family: Theme.fontFamily; font.pixelSize: 10; font.bold: true; color: Theme.textMuted }
                                    }
                                    Text { text: detailView.gh.humidity + " %"; font.family: Theme.monoFamily; font.pixelSize: 20; font.bold: true; color: Theme.text }
                                    Text { text: "Máx. " + detailView.gh.setpoints.maxHum + " %"; font.family: Theme.fontFamily; font.pixelSize: 10; color: Theme.textMuted }
                                }
                            }

                            // Radiación
                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 74
                                radius: Theme.radiusSm
                                color: Theme.surface
                                border.color: Theme.borderSubtle
                                border.width: 1

                                ColumnLayout {
                                    anchors.fill: parent
                                    anchors.margins: 9
                                    spacing: 2
                                    RowLayout {
                                        spacing: 5
                                        AppIcon { name: "sun"; size: 14; color: Theme.warn }
                                        Text { text: "RADIACIÓN"; font.family: Theme.fontFamily; font.pixelSize: 10; font.bold: true; color: Theme.textMuted }
                                    }
                                    Text { text: detailView.gh.radiation + " W/m²"; font.family: Theme.monoFamily; font.pixelSize: 18; font.bold: true; color: Theme.text }
                                    Text { text: "Mallas > " + detailView.gh.setpoints.shadeRad + " W/m²"; font.family: Theme.fontFamily; font.pixelSize: 10; color: Theme.textMuted }
                                }
                            }

                            // Evolución 24h suelo (sustituye la caja redundante de Clima Exterior)
                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 74
                                radius: Theme.radiusSm
                                color: Theme.surface
                                border.color: Theme.borderSubtle
                                border.width: 1

                                ColumnLayout {
                                    anchors.fill: parent
                                    anchors.margins: 9
                                    spacing: 4
                                    RowLayout {
                                        spacing: 5
                                        AppIcon { name: "chart"; size: 14; color: Theme.primary }
                                        Text { text: "SUELO 24 H (N/S)"; font.family: Theme.fontFamily; font.pixelSize: 10; font.bold: true; color: Theme.textMuted }
                                    }
                                    SparklineCanvas {
                                        Layout.fillWidth: true
                                        Layout.fillHeight: true
                                        ghId: detailView.gh.id
                                    }
                                }
                            }
                        }

                        Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: Theme.borderSubtle }

                        // Riego rápido por sector
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 6
                            AppIcon { name: "droplet"; size: 16; color: Theme.activeEq }
                            Text {
                                text: "RIEGO POR SECTOR"
                                font.family: Theme.fontFamily
                                font.pixelSize: 12
                                font.bold: true
                                font.letterSpacing: 0.4
                                color: Theme.text
                            }
                            Item { Layout.fillWidth: true }
                            StatusBadge {
                                visible: detailView.gh.waterCut
                                text: "Sin agua"
                                variant: "crit"
                            }
                        }

                        Repeater {
                            model: detailView.gh.sectors

                            delegate: Rectangle {
                                id: secBox
                                required property var modelData
                                Layout.fillWidth: true
                                Layout.preferredHeight: 82
                                radius: Theme.radiusSm
                                color: Theme.surface
                                border.color: secBox.modelData.valveOpen ? Theme.okBorder : Theme.borderSubtle
                                border.width: 1

                                ColumnLayout {
                                    anchors.fill: parent
                                    anchors.margins: 10
                                    spacing: 8

                                    RowLayout {
                                        Layout.fillWidth: true
                                        spacing: 6
                                        Text {
                                            text: "Sector " + secBox.modelData.id
                                            font.family: Theme.fontFamily
                                            font.pixelSize: 13
                                            font.bold: true
                                            color: Theme.text
                                        }
                                        StatusBadge {
                                            visible: secBox.modelData.valveOpen
                                            text: "Regando"
                                            variant: "ok"
                                        }
                                        StatusBadge {
                                            visible: secBox.modelData.programPaused
                                            text: "Pausado"
                                            variant: "warn"
                                            showDot: false
                                        }
                                        Item { Layout.fillWidth: true }
                                        Row {
                                            spacing: 4
                                            AppIcon { name: "soil"; size: 13; color: Theme.primary; anchors.verticalCenter: parent.verticalCenter }
                                            Text {
                                                text: secBox.modelData.soilHumidity + "%"
                                                font.family: Theme.monoFamily
                                                font.pixelSize: 12
                                                font.bold: true
                                                color: Theme.text
                                                anchors.verticalCenter: parent.verticalCenter
                                            }
                                        }
                                        Row {
                                            spacing: 4
                                            AppIcon { name: "clock"; size: 12; color: Theme.textMuted; anchors.verticalCenter: parent.verticalCenter }
                                            Text {
                                                text: secBox.modelData.lastIrrigation
                                                font.family: Theme.monoFamily
                                                font.pixelSize: 11
                                                color: Theme.textMuted
                                                anchors.verticalCenter: parent.verticalCenter
                                            }
                                        }
                                    }

                                    RowLayout {
                                        Layout.fillWidth: true
                                        spacing: 8

                                        Button {
                                            id: irrBtn
                                            Layout.fillWidth: true
                                            Layout.preferredHeight: 32
                                            onClicked: MockState.forceQuickIrrigation(detailView.gh.id, secBox.modelData.id)

                                            background: Rectangle {
                                                radius: Theme.radiusSm
                                                color: secBox.modelData.valveOpen
                                                       ? (irrBtn.down ? "#85151a" : Theme.crit)
                                                       : (irrBtn.down ? Theme.primaryHover : Theme.ok)
                                            }
                                            contentItem: ButtonLabel {
                                                iconName: secBox.modelData.valveOpen ? "stop" : "play"
                                                iconSize: 12
                                                text: secBox.modelData.valveOpen ? "Parar" : "Regar"
                                                fontSize: 12
                                                color: "#ffffff"
                                            }
                                        }

                                        Button {
                                            id: pauseBtn
                                            Layout.fillWidth: true
                                            Layout.preferredHeight: 32
                                            onClicked: MockState.togglePauseSectorProgram(detailView.gh.id, secBox.modelData.id)

                                            background: Rectangle {
                                                radius: Theme.radiusSm
                                                color: pauseBtn.down ? Theme.surfaceRecessed : Theme.surfaceSubtle
                                                border.color: Theme.borderStrong
                                                border.width: 1
                                            }
                                            contentItem: ButtonLabel {
                                                iconName: secBox.modelData.programPaused ? "play" : "pause"
                                                iconSize: 12
                                                text: secBox.modelData.programPaused ? "Reanudar" : "Pausar"
                                                fontSize: 12
                                                color: Theme.text
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        Item { Layout.fillHeight: true }
                    }
                }

                // Columna derecha (~58%): Submódulos [ Actuadores | Actividad ]
                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.preferredWidth: 132
                    color: Theme.surfaceSubtle
                    border.color: Theme.border
                    border.width: 1
                    radius: Theme.radiusSm

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 10

                        // Selector de submódulo para evitar mezclar control y log
                        RowLayout {
                            Layout.fillWidth: true

                            SubTabBar {
                                currentKey: MockState.detailSubTab
                                tabs: [
                                    { key: "actuators", label: "Actuadores", icon: "sliders" },
                                    { key: "activity",  label: "Actividad",  icon: "list", badgeCount: detailView.ghLogs.length, badgeVariant: "neutral" }
                                ]
                                onTabActivated: function(k) { MockState.detailSubTab = k }
                            }

                            Item { Layout.fillWidth: true }
                        }

                        // SUBMÓDULO 1: Actuadores (3 clima + bomba HOA)
                        ColumnLayout {
                            visible: MockState.detailSubTab === "actuators"
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            spacing: 10

                            Repeater {
                                model: [
                                    { key: "calefaccion", icon: "flame" },
                                    { key: "ventanas",    icon: "window" },
                                    { key: "mallas",      icon: "shade" }
                                ]

                                delegate: Rectangle {
                                    id: eqRow
                                    required property var modelData
                                    readonly property var act: detailView.gh.actuators[eqRow.modelData.key]
                                    readonly property bool isManual: act.mode === "manual"

                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 62
                                    radius: Theme.radiusSm
                                    color: eqRow.isManual ? Theme.manualBg : Theme.surface
                                    border.color: eqRow.isManual ? Theme.manualBorder : Theme.borderSubtle
                                    border.width: 1

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: 12
                                        anchors.rightMargin: 12
                                        spacing: 10

                                        Rectangle {
                                            Layout.preferredWidth: 36
                                            Layout.preferredHeight: 36
                                            radius: Theme.radiusSm
                                            color: eqRow.act.on ? Theme.activeEqSoft : Theme.surfaceSubtle
                                            border.color: eqRow.act.on ? Theme.activeEqBorder : Theme.borderSubtle
                                            border.width: 1

                                            AppIcon {
                                                anchors.centerIn: parent
                                                name: eqRow.modelData.icon
                                                size: 19
                                                color: eqRow.act.on ? Theme.activeEq : Theme.textSecondary
                                            }
                                        }

                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            spacing: 2
                                            Text {
                                                Layout.fillWidth: true
                                                text: eqRow.act.label
                                                font.family: Theme.fontFamily
                                                font.pixelSize: 14
                                                font.bold: true
                                                color: Theme.text
                                            }
                                            RowLayout {
                                                Layout.fillWidth: true
                                                spacing: 6
                                                Rectangle {
                                                    Layout.preferredWidth: 8
                                                    Layout.preferredHeight: 8
                                                    radius: 2
                                                    color: eqRow.act.on ? Theme.activeEq : Theme.borderStrong
                                                }
                                                Text {
                                                    text: eqRow.act.on ? eqRow.act.onText : eqRow.act.offText
                                                    font.family: Theme.fontFamily
                                                    font.pixelSize: 12
                                                    font.bold: eqRow.act.on
                                                    color: eqRow.act.on ? Theme.activeEq : Theme.textSecondary
                                                }
                                                StatusBadge {
                                                    visible: eqRow.isManual
                                                    text: "Manual"
                                                    variant: "manual"
                                                    showDot: false
                                                }
                                                Item { Layout.fillWidth: true }
                                            }
                                        }

                                        // Selector Auto / Manual
                                        Row {
                                            spacing: 0

                                            Button {
                                                implicitHeight: 34
                                                leftPadding: 11
                                                rightPadding: 11
                                                onClicked: MockState.requestActuatorMode(detailView.gh.id, eqRow.modelData.key, "auto")
                                                background: Rectangle {
                                                    color: !eqRow.isManual ? Theme.primary : Theme.surface
                                                    border.color: !eqRow.isManual ? Theme.primaryHover : Theme.borderStrong
                                                    border.width: 1
                                                }
                                                contentItem: ButtonLabel {
                                                    iconName: "auto"
                                                    iconSize: 13
                                                    text: "Auto"
                                                    fontSize: 12
                                                    spacing: 5
                                                    color: !eqRow.isManual ? "#ffffff" : Theme.text
                                                    iconColor: !eqRow.isManual ? "#ffffff" : Theme.textSecondary
                                                }
                                            }

                                            Button {
                                                implicitHeight: 34
                                                leftPadding: 11
                                                rightPadding: 11
                                                onClicked: MockState.requestActuatorMode(detailView.gh.id, eqRow.modelData.key, "manual")
                                                background: Rectangle {
                                                    color: eqRow.isManual ? Theme.manual : Theme.surface
                                                    border.color: eqRow.isManual ? Theme.manual : Theme.borderStrong
                                                    border.width: 1
                                                }
                                                contentItem: ButtonLabel {
                                                    iconName: "hand"
                                                    iconSize: 13
                                                    text: "Manual"
                                                    fontSize: 12
                                                    spacing: 5
                                                    color: eqRow.isManual ? "#ffffff" : Theme.text
                                                    iconColor: eqRow.isManual ? "#ffffff" : Theme.textSecondary
                                                }
                                            }
                                        }

                                        // Botón acción directa
                                        Button {
                                            id: actToggleBtn
                                            Layout.preferredWidth: 110
                                            Layout.preferredHeight: 34
                                            onClicked: MockState.requestActuatorToggle(detailView.gh.id, eqRow.modelData.key)

                                            background: Rectangle {
                                                radius: Theme.radiusSm
                                                color: eqRow.act.on
                                                       ? (actToggleBtn.down ? "#85151a" : Theme.crit)
                                                       : (actToggleBtn.down ? Theme.primaryHover : Theme.primary)
                                            }
                                            contentItem: ButtonLabel {
                                                iconName: eqRow.act.on ? "stop" : "play"
                                                iconSize: 11
                                                text: eqRow.act.on ? eqRow.act.offVerb : eqRow.act.onVerb
                                                fontSize: 12
                                                spacing: 5
                                                color: "#ffffff"
                                            }
                                        }
                                    }
                                }
                            }

                            // Bomba de riego con componente PumpSelectorHOA unificado (Consistencia interna)
                            Rectangle {
                                id: pumpRow
                                readonly property var bomba: detailView.gh.actuators.bomba
                                readonly property string hoa: bomba.mode === "auto" ? "auto" : (bomba.on ? "on" : "off")
                                readonly property bool isFault: detailView.gh.pumpFault

                                Layout.fillWidth: true
                                Layout.preferredHeight: 68
                                radius: Theme.radiusSm
                                color: pumpRow.isFault ? Theme.critBg : (pumpRow.hoa !== "auto" ? Theme.manualBg : Theme.surface)
                                border.color: pumpRow.isFault ? Theme.critBorder : (pumpRow.hoa !== "auto" ? Theme.manualBorder : Theme.borderSubtle)
                                border.width: 1

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 12
                                    anchors.rightMargin: 12
                                    spacing: 10

                                    Rectangle {
                                        Layout.preferredWidth: 36
                                        Layout.preferredHeight: 36
                                        radius: Theme.radiusSm
                                        color: pumpRow.isFault ? Theme.critBg : (pumpRow.bomba.on ? Theme.activeEqSoft : Theme.surfaceSubtle)
                                        border.color: pumpRow.isFault ? Theme.critBorder : (pumpRow.bomba.on ? Theme.activeEqBorder : Theme.borderSubtle)
                                        border.width: 1

                                        AppIcon {
                                            anchors.centerIn: parent
                                            name: "pump"
                                            size: 19
                                            color: pumpRow.isFault ? Theme.crit : (pumpRow.bomba.on ? Theme.activeEq : Theme.textSecondary)
                                        }
                                    }

                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 2
                                        Text {
                                            Layout.fillWidth: true
                                            text: "Bomba de riego"
                                            font.family: Theme.fontFamily
                                            font.pixelSize: 14
                                            font.bold: true
                                            color: Theme.text
                                        }
                                        Text {
                                            Layout.fillWidth: true
                                            text: pumpRow.isFault ? "Averiada"
                                                  : (pumpRow.hoa === "on" ? "Marcha manual"
                                                     : (pumpRow.hoa === "off" ? "Parada manual"
                                                        : (pumpRow.bomba.on ? "Impulsando (Auto)" : "En espera (Auto)")))
                                            font.family: Theme.fontFamily
                                            font.pixelSize: 12
                                            color: pumpRow.isFault ? Theme.crit : Theme.textSecondary
                                        }
                                    }

                                    PumpSelectorHOA {
                                        Layout.preferredWidth: 295
                                        stateKey: pumpRow.hoa
                                        faultBlocked: pumpRow.isFault
                                        buttonHeight: 34
                                        onChoiceSelected: function(choice) {
                                            MockState.setPumpHOA(detailView.gh.id, choice)
                                        }
                                    }
                                }
                            }

                            Item { Layout.fillHeight: true }
                        }

                        // SUBMÓDULO 2: Actividad del invernadero a pantalla limpia
                        Rectangle {
                            visible: MockState.detailSubTab === "activity"
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            radius: Theme.radiusSm
                            color: Theme.surface
                            border.color: Theme.borderSubtle
                            border.width: 1
                            clip: true

                            ListView {
                                anchors.fill: parent
                                clip: true
                                model: detailView.ghLogs

                                delegate: Rectangle {
                                    id: ghEvRow
                                    required property var modelData
                                    required property int index
                                    width: ListView.view ? ListView.view.width : 400
                                    implicitHeight: Math.max(36, evDescTxt.implicitHeight + 14)
                                    color: ghEvRow.index % 2 === 0 ? Theme.surface : Theme.surfaceSubtle

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: 12
                                        anchors.rightMargin: 12
                                        spacing: 10
                                        Text {
                                            Layout.preferredWidth: 102
                                            text: ghEvRow.modelData.time
                                            font.family: Theme.monoFamily
                                            font.pixelSize: 11
                                            color: Theme.textMuted
                                        }
                                        Text {
                                            Layout.preferredWidth: 74
                                            text: ghEvRow.modelData.type.toUpperCase()
                                            font.family: Theme.fontFamily
                                            font.pixelSize: 10
                                            font.bold: true
                                            color: ghEvRow.modelData.severity === "crit" ? Theme.crit
                                                   : (ghEvRow.modelData.severity === "warn" ? Theme.warn : Theme.primary)
                                        }
                                        Text {
                                            id: evDescTxt
                                            Layout.fillWidth: true
                                            text: ghEvRow.modelData.desc
                                            font.family: Theme.fontFamily
                                            font.pixelSize: 12
                                            color: Theme.textSecondary
                                            wrapMode: Text.WordWrap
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
}
