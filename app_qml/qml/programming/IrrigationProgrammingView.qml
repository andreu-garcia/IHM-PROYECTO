pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../theme"
import "../state"
import "../components"

// C-05: Riego (Caseta 1024x600) / Programación Modular (Oficina 1920x1080)
// - Consistencia interna: GreenhouseTabs arriba (igual que Supervisión y Tendencias).
// - Oficina: modularizada en 2 submódulos mediante SubTabBar (Riego | Consignas climáticas).
ColumnLayout {
    id: progView
    spacing: 0

    readonly property var gh: MockState.revision >= 0 ? MockState.getGh(MockState.selectedGhId) : MockState.greenhouses[0]
    readonly property var bomba: gh.actuators.bomba
    readonly property string hoaState: bomba.mode === "auto" ? "auto" : (bomba.on ? "on" : "off")
    readonly property bool hasAlarmBanner: MockState.activeAlarms.length > 0

    property string irrValidationMsg: ""
    property bool irrValidationError: false
    property string climateValidationMsg: ""
    property bool climateValidationError: false

    function syncSetpointFields() {
        fMinHeat.text = String(gh.setpoints.minHeat)
        fPreMargin.text = String(gh.setpoints.preMargin)
        fVentOpen.text = String(gh.setpoints.ventOpen)
        fShadeRad.text = String(gh.setpoints.shadeRad)
        fMaxHumAir.text = String(gh.setpoints.maxHum)
    }

    onGhChanged: syncSetpointFields()
    Component.onCompleted: syncSetpointFields()

    function pumpStatusLabel() {
        if (gh.pumpFault) return "Averiada"
        if (hoaState === "on") return "Marcha manual"
        if (hoaState === "off") return "Parada manual"
        if (bomba.on) return "Impulsando (Auto)"
        return "En espera (Auto)"
    }

    function sectorScheduleSummary(sec) {
        if (!sec.cycles || sec.cycles.length === 0) return "Sin ciclos"
        var parts = []
        for (var i = 0; i < sec.cycles.length; ++i) {
            parts.push(sec.cycles[i].start + " (" + sec.cycles[i].duration + "m)")
        }
        return parts.join(" · ")
    }

    // =========================================================================
    // PESTAÑAS UNIFICADAS POR INVERNADERO (GreenhouseTabs)
    // =========================================================================
    GreenhouseTabs {
        selectedId: progView.gh.id
        showOverviewTab: false
        statusMode: "irrigation"
        onTabSelected: function(tabId) { MockState.navigate("c05", tabId) }
    }

    // =========================================================================
    // CUERPO DE LA CARPETA (Región Común)
    // =========================================================================
    Rectangle {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.topMargin: -2
        color: Theme.surface
        border.color: Theme.borderStrong
        border.width: 1
        radius: Theme.radius

        // ---------------------------------------------------------------------
        // CASETA (1024x600): Bomba HOA + 2 sectores táctiles en paralelo (0 scroll)
        // ---------------------------------------------------------------------
        ColumnLayout {
            visible: MockState.isCaseta
            anchors.fill: parent
            anchors.margins: progView.hasAlarmBanner ? 10 : 14
            spacing: progView.hasAlarmBanner ? 10 : 12

            // Panel de bomba de riego HOA
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: progView.hasAlarmBanner ? 72 : 80
                radius: Theme.radiusSm
                color: progView.gh.pumpFault ? Theme.critBg
                       : (progView.hoaState !== "auto" ? Theme.manualBg : Theme.surfaceSubtle)
                border.color: progView.gh.pumpFault ? Theme.critBorder
                              : (progView.hoaState !== "auto" ? Theme.manualBorder : Theme.border)
                border.width: 1

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.rightMargin: 14
                    spacing: 12

                    Rectangle {
                        Layout.preferredWidth: 42
                        Layout.preferredHeight: 42
                        radius: Theme.radiusSm
                        color: progView.gh.pumpFault ? Theme.critBg : (progView.bomba.on ? Theme.activeEqSoft : Theme.surface)
                        border.color: progView.gh.pumpFault ? Theme.critBorder : (progView.bomba.on ? Theme.activeEqBorder : Theme.borderSubtle)
                        border.width: 1

                        AppIcon {
                            anchors.centerIn: parent
                            name: "pump"
                            size: 22
                            color: progView.gh.pumpFault ? Theme.crit : (progView.bomba.on ? Theme.activeEq : Theme.textSecondary)
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 3

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8
                            Text {
                                text: "Bomba de riego"
                                font.family: Theme.fontFamily
                                font.pixelSize: 16
                                font.bold: true
                                color: Theme.text
                            }
                            StatusBadge { visible: progView.gh.waterCut; text: "Sin agua"; variant: "crit" }
                            StatusBadge { visible: progView.gh.pumpFault; text: "Averiada"; variant: "crit" }
                            Item { Layout.fillWidth: true }
                        }

                        Text {
                            Layout.fillWidth: true
                            text: progView.pumpStatusLabel()
                            font.family: Theme.fontFamily
                            font.pixelSize: 13
                            font.bold: true
                            color: progView.gh.pumpFault ? Theme.crit : Theme.textSecondary
                        }
                    }

                    PumpSelectorHOA {
                        Layout.preferredWidth: 370
                        stateKey: progView.hoaState
                        faultBlocked: progView.gh.pumpFault
                        buttonHeight: progView.hasAlarmBanner ? 44 : Theme.touchMin
                        onChoiceSelected: function(choice) { MockState.setPumpHOA(progView.gh.id, choice) }
                    }
                }
            }

            // 2 sectores en paralelo (Norte | Sur)
            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 12

                Repeater {
                    model: progView.gh.sectors

                    delegate: Rectangle {
                        id: cSecCard
                        required property var modelData
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: Theme.radiusSm
                        color: Theme.surfaceSubtle
                        border.color: cSecCard.modelData.valveOpen ? Theme.okBorder : Theme.border
                        border.width: cSecCard.modelData.valveOpen ? 2 : 1

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: progView.hasAlarmBanner ? 11 : 14
                            spacing: progView.hasAlarmBanner ? 8 : 10

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 6
                                Text {
                                    text: "Sector " + cSecCard.modelData.id
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 17
                                    font.bold: true
                                    color: Theme.text
                                }
                                Item { Layout.fillWidth: true }
                                StatusBadge { visible: cSecCard.modelData.valveOpen; text: "Regando"; variant: "ok" }
                                StatusBadge {
                                    text: cSecCard.modelData.programPaused ? "Pausado" : "Activo"
                                    variant: cSecCard.modelData.programPaused ? "warn" : "neutral"
                                    showDot: false
                                }
                            }

                            // 2 lecturas compactas con iconos
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8

                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: progView.hasAlarmBanner ? 56 : 64
                                    radius: Theme.radiusSm
                                    color: Theme.surface
                                    border.color: Theme.borderSubtle
                                    border.width: 1

                                    Row {
                                        anchors.centerIn: parent
                                        spacing: 8
                                        AppIcon { name: "soil"; size: 22; color: Theme.primary; anchors.verticalCenter: parent.verticalCenter }
                                        Text {
                                            text: cSecCard.modelData.soilHumidity + " %"
                                            font.family: Theme.monoFamily
                                            font.pixelSize: 22
                                            font.bold: true
                                            color: cSecCard.modelData.soilHumidity < 56 ? Theme.warn : Theme.text
                                            anchors.verticalCenter: parent.verticalCenter
                                        }
                                    }
                                }

                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: progView.hasAlarmBanner ? 56 : 64
                                    radius: Theme.radiusSm
                                    color: Theme.surface
                                    border.color: Theme.borderSubtle
                                    border.width: 1

                                    Row {
                                        anchors.centerIn: parent
                                        spacing: 8
                                        AppIcon { name: "clock"; size: 20; color: Theme.textMuted; anchors.verticalCenter: parent.verticalCenter }
                                        Text {
                                            text: cSecCard.modelData.lastIrrigation
                                            font.family: Theme.monoFamily
                                            font.pixelSize: 22
                                            font.bold: true
                                            color: Theme.text
                                            anchors.verticalCenter: parent.verticalCenter
                                        }
                                    }
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 6
                                AppIcon { name: "calendar"; size: 15; color: Theme.textMuted }
                                Text {
                                    Layout.fillWidth: true
                                    text: progView.sectorScheduleSummary(cSecCard.modelData)
                                    font.family: Theme.monoFamily
                                    font.pixelSize: 13
                                    color: Theme.textSecondary
                                    elide: Text.ElideRight
                                }
                            }

                            Item { Layout.fillHeight: true }

                            // Botones táctiles grandes (>= 48px) con iconos
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8

                                Button {
                                    id: cIrrBtn
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: Theme.touchMin
                                    onClicked: MockState.forceQuickIrrigation(progView.gh.id, cSecCard.modelData.id)

                                    background: Rectangle {
                                        radius: Theme.radiusSm
                                        color: cSecCard.modelData.valveOpen
                                               ? (cIrrBtn.down ? "#85151a" : Theme.crit)
                                               : (cIrrBtn.down ? Theme.primaryHover : Theme.ok)
                                    }
                                    contentItem: ButtonLabel {
                                        iconName: cSecCard.modelData.valveOpen ? "stop" : "play"
                                        iconSize: 14
                                        text: cSecCard.modelData.valveOpen ? "Parar" : "Regar ahora"
                                        fontSize: 14
                                        spacing: 7
                                        color: "#ffffff"
                                    }
                                }

                                Button {
                                    id: cPauseBtn
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: Theme.touchMin
                                    onClicked: MockState.togglePauseSectorProgram(progView.gh.id, cSecCard.modelData.id)

                                    background: Rectangle {
                                        radius: Theme.radiusSm
                                        color: cPauseBtn.down ? Theme.surfaceRecessed : Theme.surface
                                        border.color: Theme.borderStrong
                                        border.width: 2
                                    }
                                    contentItem: ButtonLabel {
                                        iconName: cSecCard.modelData.programPaused ? "play" : "pause"
                                        iconSize: 13
                                        text: cSecCard.modelData.programPaused ? "Reanudar" : "Pausar"
                                        fontSize: 13
                                        spacing: 7
                                        color: Theme.text
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        // ---------------------------------------------------------------------
        // OFICINA (1920x1080): Modularizada en 2 submódulos (Riego | Consignas clima)
        // ---------------------------------------------------------------------
        ColumnLayout {
            visible: !MockState.isCaseta
            anchors.fill: parent
            anchors.margins: 14
            spacing: 12

            // Barra de submódulo (separa Programación de Riego de Consignas Climáticas)
            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                SubTabBar {
                    currentKey: MockState.programmingSubTab
                    tabs: [
                        { key: "irrigation", label: "Programación de Riego", icon: "droplet" },
                        { key: "climate",    label: "Consignas Climáticas",  icon: "thermometer" }
                    ]
                    onTabActivated: function(k) { MockState.programmingSubTab = k }
                }

                Item { Layout.fillWidth: true }

                Text {
                    text: MockState.programmingSubTab === "irrigation"
                          ? "Bomba única · Validación anti-solapamiento"
                          : ("Umbrales automáticos · " + progView.gh.crop)
                    font.family: Theme.fontFamily
                    font.pixelSize: 12
                    color: Theme.textMuted
                }
            }

            // =================================================================
            // SUBMÓDULO 1 OFICINA: PROGRAMACIÓN DE RIEGO (sin scroll apretado)
            // =================================================================
            ColumnLayout {
                visible: MockState.programmingSubTab === "irrigation"
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 12

                // Línea temporal global 24h
                IrrigationTimeline24h {
                    Layout.fillWidth: true
                    highlightGhId: progView.gh.id
                }

                RowLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 14

                    // Izquierda: Sectores Norte y Sur
                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.preferredWidth: 135
                        spacing: 10

                        Repeater {
                            model: progView.gh.sectors

                            delegate: Rectangle {
                                id: ofSecBlock
                                required property var modelData
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                radius: Theme.radiusSm
                                color: Theme.surfaceSubtle
                                border.color: Theme.border
                                border.width: 1

                                ColumnLayout {
                                    anchors.fill: parent
                                    anchors.margins: 12
                                    spacing: 8

                                    RowLayout {
                                        Layout.fillWidth: true
                                        spacing: 8

                                        Text {
                                            text: "Sector " + ofSecBlock.modelData.id
                                            font.family: Theme.fontFamily
                                            font.pixelSize: 14
                                            font.bold: true
                                            color: Theme.text
                                        }

                                        Row {
                                            spacing: 4
                                            AppIcon { name: "soil"; size: 14; color: Theme.primary; anchors.verticalCenter: parent.verticalCenter }
                                            Text {
                                                text: ofSecBlock.modelData.soilHumidity + "%"
                                                font.family: Theme.monoFamily
                                                font.pixelSize: 12
                                                font.bold: true
                                                color: Theme.textSecondary
                                                anchors.verticalCenter: parent.verticalCenter
                                            }
                                        }

                                        StatusBadge {
                                            text: ofSecBlock.modelData.programPaused ? "Pausado" : "Activo"
                                            variant: ofSecBlock.modelData.programPaused ? "warn" : "ok"
                                            showDot: false
                                        }

                                        Item { Layout.fillWidth: true }

                                        Button {
                                            implicitHeight: 30
                                            leftPadding: 10
                                            rightPadding: 10
                                            onClicked: MockState.togglePauseSectorProgram(progView.gh.id, ofSecBlock.modelData.id)
                                            background: Rectangle {
                                                radius: Theme.radiusSm
                                                color: Theme.surface
                                                border.color: Theme.borderStrong
                                                border.width: 1
                                            }
                                            contentItem: ButtonLabel {
                                                iconName: ofSecBlock.modelData.programPaused ? "play" : "pause"
                                                iconSize: 11
                                                text: ofSecBlock.modelData.programPaused ? "Reanudar" : "Pausar"
                                                fontSize: 11
                                                spacing: 5
                                                color: Theme.text
                                            }
                                        }

                                        Button {
                                            implicitHeight: 30
                                            leftPadding: 10
                                            rightPadding: 10
                                            onClicked: MockState.forceQuickIrrigation(progView.gh.id, ofSecBlock.modelData.id)
                                            background: Rectangle {
                                                radius: Theme.radiusSm
                                                color: ofSecBlock.modelData.valveOpen ? Theme.crit : Theme.ok
                                            }
                                            contentItem: ButtonLabel {
                                                iconName: ofSecBlock.modelData.valveOpen ? "stop" : "play"
                                                iconSize: 11
                                                text: ofSecBlock.modelData.valveOpen ? "Parar" : "Regar"
                                                fontSize: 11
                                                spacing: 5
                                                color: "#ffffff"
                                            }
                                        }
                                    }

                                    Text {
                                        visible: ofSecBlock.modelData.cycles.length === 0
                                        text: "Sin ciclos programados."
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 12
                                        color: Theme.textMuted
                                    }

                                    ListView {
                                        Layout.fillWidth: true
                                        Layout.fillHeight: true
                                        clip: true
                                        spacing: 6
                                        model: ofSecBlock.modelData.cycles

                                        delegate: Rectangle {
                                            id: cyRow
                                            required property var modelData
                                            width: ListView.view ? ListView.view.width : 350
                                            height: 44
                                            radius: Theme.radiusSm
                                            color: Theme.surface
                                            border.color: Theme.borderSubtle
                                            border.width: 1

                                            RowLayout {
                                                anchors.fill: parent
                                                anchors.leftMargin: 10
                                                anchors.rightMargin: 8
                                                spacing: 8

                                                AppIcon { name: "clock"; size: 15; color: Theme.primary }

                                                ColumnLayout {
                                                    Layout.fillWidth: true
                                                    spacing: 1
                                                    Text {
                                                        Layout.fillWidth: true
                                                        text: cyRow.modelData.start + " · " + cyRow.modelData.duration + " min · " + cyRow.modelData.days
                                                        font.family: Theme.monoFamily
                                                        font.pixelSize: 12
                                                        font.bold: true
                                                        color: Theme.text
                                                    }
                                                    Text {
                                                        Layout.fillWidth: true
                                                        text: "Si suelo < " + cyRow.modelData.maxHum + "%"
                                                        font.family: Theme.fontFamily
                                                        font.pixelSize: 11
                                                        color: Theme.textMuted
                                                    }
                                                }

                                                Button {
                                                    implicitHeight: 30
                                                    implicitWidth: 34
                                                    onClicked: MockState.deleteIrrigationCycle(progView.gh.id, ofSecBlock.modelData.id, cyRow.modelData.id)
                                                    background: Rectangle {
                                                        radius: Theme.radiusSm
                                                        color: Theme.critBg
                                                        border.color: Theme.critBorder
                                                        border.width: 1
                                                    }
                                                    contentItem: ButtonLabel {
                                                        iconName: "trash"
                                                        iconSize: 15
                                                        color: Theme.crit
                                                    }
                                                }
                                            }
                                        }

                                        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
                                    }
                                }
                            }
                        }
                    }

                    // Derecha: Panel dedicado a añadir ciclo
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.preferredWidth: 95
                        radius: Theme.radiusSm
                        color: Theme.surfaceSubtle
                        border.color: Theme.border
                        border.width: 1

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 14
                            spacing: 10

                            RowLayout {
                                spacing: 7
                                AppIcon { name: "plus"; size: 16; color: Theme.primary }
                                Text {
                                    text: "NUEVO CICLO DE RIEGO"
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 13
                                    font.bold: true
                                    color: Theme.text
                                }
                            }

                            Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: Theme.borderSubtle }

                            component StyledInput: TextField {
                                id: sIn
                                Layout.fillWidth: true
                                Layout.preferredHeight: 36
                                font.family: Theme.monoFamily
                                font.pixelSize: 13
                                color: Theme.text
                                selectionColor: Theme.primarySoft
                                selectedTextColor: Theme.text
                                leftPadding: 10
                                rightPadding: 10
                                background: Rectangle {
                                    radius: Theme.radiusSm
                                    color: Theme.surface
                                    border.color: sIn.activeFocus ? Theme.primary : Theme.borderStrong
                                    border.width: sIn.activeFocus ? 2 : 1
                                }
                            }

                            GridLayout {
                                Layout.fillWidth: true
                                columns: 2
                                columnSpacing: 10
                                rowSpacing: 10

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 4
                                    Text { text: "Sector"; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: true; color: Theme.textSecondary }
                                    ComboBox {
                                        id: fSector
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 36
                                        model: ["Norte", "Sur"]
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 13

                                        background: Rectangle {
                                            radius: Theme.radiusSm
                                            color: Theme.surface
                                            border.color: fSector.activeFocus ? Theme.primary : Theme.borderStrong
                                            border.width: fSector.activeFocus ? 2 : 1
                                        }
                                        contentItem: Text {
                                            leftPadding: 10
                                            rightPadding: fSector.indicator.width + 8
                                            text: fSector.displayText
                                            font.family: Theme.fontFamily
                                            font.pixelSize: 13
                                            font.bold: true
                                            color: Theme.text
                                            verticalAlignment: Text.AlignVCenter
                                            elide: Text.ElideRight
                                        }
                                        indicator: AppIcon {
                                            x: fSector.width - width - 10
                                            y: (fSector.height - height) / 2
                                            name: "chevron-down"
                                            size: 16
                                            color: Theme.textSecondary
                                        }
                                    }
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 4
                                    Text { text: "Inicio (HH:MM)"; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: true; color: Theme.textSecondary }
                                    StyledInput { id: fStart; text: "18:30" }
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 4
                                    Text { text: "Duración (min)"; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: true; color: Theme.textSecondary }
                                    StyledInput { id: fDur; text: "15" }
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 4
                                    Text { text: "Suelo máx. (%)"; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: true; color: Theme.textSecondary }
                                    StyledInput { id: fMaxHum; text: "65" }
                                }
                            }

                            Rectangle {
                                visible: progView.irrValidationMsg.length > 0
                                Layout.fillWidth: true
                                implicitHeight: irrValTxt.implicitHeight + 14
                                radius: Theme.radiusSm
                                color: progView.irrValidationError ? Theme.critBg : Theme.okBg
                                border.color: progView.irrValidationError ? Theme.critBorder : Theme.okBorder
                                border.width: 1

                                Text {
                                    id: irrValTxt
                                    anchors.fill: parent
                                    anchors.margins: 7
                                    text: progView.irrValidationMsg
                                    wrapMode: Text.WordWrap
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 12
                                    font.bold: true
                                    color: progView.irrValidationError ? Theme.crit : Theme.ok
                                }
                            }

                            Button {
                                id: addCycBtn
                                Layout.fillWidth: true
                                Layout.preferredHeight: 38
                                onClicked: {
                                    var res = MockState.requestAddIrrigationCycle(
                                        progView.gh.id,
                                        fSector.currentText,
                                        fStart.text.trim(),
                                        Number(fDur.text),
                                        Number(fMaxHum.text),
                                        "L-M-X-J-V-S-D"
                                    )
                                    progView.irrValidationError = !res.ok
                                    progView.irrValidationMsg = res.message
                                }

                                background: Rectangle {
                                    radius: Theme.radiusSm
                                    color: addCycBtn.down ? Theme.primaryHover : Theme.primary
                                }
                                contentItem: ButtonLabel {
                                    iconName: "plus"
                                    iconSize: 15
                                    text: "Validar y añadir"
                                    fontSize: 13
                                    spacing: 7
                                    color: "#ffffff"
                                }
                            }

                            Item { Layout.fillHeight: true }
                        }
                    }
                }
            }

            // =================================================================
            // SUBMÓDULO 2 OFICINA: CONSIGNAS CLIMÁTICAS (despejado y visual)
            // =================================================================
            RowLayout {
                visible: MockState.programmingSubTab === "climate"
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 14

                // Izquierda: Formulario estructurado con iconos
                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.preferredWidth: 135
                    radius: Theme.radiusSm
                    color: Theme.surfaceSubtle
                    border.color: Theme.border
                    border.width: 1

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 16
                        spacing: 12

                        RowLayout {
                            spacing: 8
                            AppIcon { name: "sliders"; size: 17; color: Theme.primary }
                            Text {
                                text: "UMBRALES DE AUTOMATIZACIÓN — " + progView.gh.name.toUpperCase()
                                font.family: Theme.fontFamily
                                font.pixelSize: 13
                                font.bold: true
                                color: Theme.text
                            }
                        }

                        Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: Theme.borderSubtle }

                        component ClimInput: TextField {
                            id: cIn
                            Layout.fillWidth: true
                            Layout.preferredHeight: 38
                            font.family: Theme.monoFamily
                            font.pixelSize: 14
                            color: Theme.text
                            selectionColor: Theme.primarySoft
                            selectedTextColor: Theme.text
                            leftPadding: 10
                            rightPadding: 10
                            background: Rectangle {
                                radius: Theme.radiusSm
                                color: Theme.surface
                                border.color: cIn.activeFocus ? Theme.primary : Theme.borderStrong
                                border.width: cIn.activeFocus ? 2 : 1
                            }
                        }

                        GridLayout {
                            Layout.fillWidth: true
                            columns: 2
                            columnSpacing: 14
                            rowSpacing: 12

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 4
                                Row {
                                    spacing: 5
                                    AppIcon { name: "flame"; size: 14; color: Theme.crit; anchors.verticalCenter: parent.verticalCenter }
                                    Text { text: "Calefacción mín. (°C)"; font.family: Theme.fontFamily; font.pixelSize: 12; font.bold: true; color: Theme.textSecondary; anchors.verticalCenter: parent.verticalCenter }
                                }
                                ClimInput { id: fMinHeat }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 4
                                Row {
                                    spacing: 5
                                    AppIcon { name: "warn"; size: 14; color: Theme.warn; anchors.verticalCenter: parent.verticalCenter }
                                    Text { text: "Margen pre-alerta (°C)"; font.family: Theme.fontFamily; font.pixelSize: 12; font.bold: true; color: Theme.textSecondary; anchors.verticalCenter: parent.verticalCenter }
                                }
                                ClimInput { id: fPreMargin }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 4
                                Row {
                                    spacing: 5
                                    AppIcon { name: "window"; size: 14; color: Theme.activeEq; anchors.verticalCenter: parent.verticalCenter }
                                    Text { text: "Ventilación (°C)"; font.family: Theme.fontFamily; font.pixelSize: 12; font.bold: true; color: Theme.textSecondary; anchors.verticalCenter: parent.verticalCenter }
                                }
                                ClimInput { id: fVentOpen }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 4
                                Row {
                                    spacing: 5
                                    AppIcon { name: "shade"; size: 14; color: Theme.warn; anchors.verticalCenter: parent.verticalCenter }
                                    Text { text: "Mallas radiación (W/m²)"; font.family: Theme.fontFamily; font.pixelSize: 12; font.bold: true; color: Theme.textSecondary; anchors.verticalCenter: parent.verticalCenter }
                                }
                                ClimInput { id: fShadeRad }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                Layout.columnSpan: 2
                                spacing: 4
                                Row {
                                    spacing: 5
                                    AppIcon { name: "droplet"; size: 14; color: Theme.activeEq; anchors.verticalCenter: parent.verticalCenter }
                                    Text { text: "Humedad relativa máx. (%)"; font.family: Theme.fontFamily; font.pixelSize: 12; font.bold: true; color: Theme.textSecondary; anchors.verticalCenter: parent.verticalCenter }
                                }
                                ClimInput { id: fMaxHumAir }
                            }
                        }

                        Rectangle {
                            visible: progView.climateValidationMsg.length > 0
                            Layout.fillWidth: true
                            implicitHeight: climValTxt.implicitHeight + 14
                            radius: Theme.radiusSm
                            color: progView.climateValidationError ? Theme.critBg : Theme.okBg
                            border.color: progView.climateValidationError ? Theme.critBorder : Theme.okBorder
                            border.width: 1

                            Text {
                                id: climValTxt
                                anchors.fill: parent
                                anchors.margins: 7
                                text: progView.climateValidationMsg
                                wrapMode: Text.WordWrap
                                font.family: Theme.fontFamily
                                font.pixelSize: 12
                                font.bold: true
                                color: progView.climateValidationError ? Theme.crit : Theme.ok
                            }
                        }

                        Button {
                            id: saveClimBtn
                            Layout.fillWidth: true
                            Layout.preferredHeight: 40
                            onClicked: {
                                var res = MockState.requestSaveClimateSetpoints(
                                    progView.gh.id,
                                    Number(fMinHeat.text),
                                    Number(fPreMargin.text),
                                    Number(fVentOpen.text),
                                    Number(fShadeRad.text),
                                    Number(fMaxHumAir.text)
                                )
                                progView.climateValidationError = !res.ok
                                progView.climateValidationMsg = res.message
                            }

                            background: Rectangle {
                                radius: Theme.radiusSm
                                color: saveClimBtn.down ? Theme.primaryHover : Theme.primary
                            }
                            contentItem: ButtonLabel {
                                iconName: "check"
                                iconSize: 15
                                text: "Guardar consignas"
                                fontSize: 13
                                spacing: 7
                                color: "#ffffff"
                            }
                        }

                        Item { Layout.fillHeight: true }
                    }
                }

                // Derecha: Vista visual en tiempo real de la banda térmica configurada
                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.preferredWidth: 95
                    radius: Theme.radiusSm
                    color: Theme.surfaceSubtle
                    border.color: Theme.border
                    border.width: 1

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 16
                        spacing: 14

                        RowLayout {
                            spacing: 7
                            AppIcon { name: "thermometer"; size: 17; color: Theme.primary }
                            Text {
                                text: "BANDA TÉRMICA · " + progView.gh.crop.toUpperCase()
                                font.family: Theme.fontFamily
                                font.pixelSize: 13
                                font.bold: true
                                color: Theme.text
                            }
                        }

                        Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: Theme.borderSubtle }

                        // Esquema visual 0..40 °C
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 6

                            Rectangle {
                                id: previewBar
                                Layout.fillWidth: true
                                Layout.preferredHeight: 24
                                radius: Theme.radiusSm
                                color: "#dcd6c9"
                                clip: true

                                readonly property real minVal: isNaN(Number(fMinHeat.text)) ? progView.gh.setpoints.minHeat : Number(fMinHeat.text)
                                readonly property real preVal: minVal + (isNaN(Number(fPreMargin.text)) ? progView.gh.setpoints.preMargin : Number(fPreMargin.text))
                                readonly property real ventVal: isNaN(Number(fVentOpen.text)) ? progView.gh.setpoints.ventOpen : Number(fVentOpen.text)

                                // Zona calefacción
                                Rectangle {
                                    x: 0
                                    width: previewBar.width * Math.max(0, Math.min(1, previewBar.minVal / 40.0))
                                    height: parent.height
                                    color: Theme.critBorder
                                }

                                // Zona pre-alerta
                                Rectangle {
                                    x: previewBar.width * Math.max(0, Math.min(1, previewBar.minVal / 40.0))
                                    width: previewBar.width * Math.max(0, Math.min(1, (previewBar.preVal - previewBar.minVal) / 40.0))
                                    height: parent.height
                                    color: Theme.warnBorder
                                }

                                // Zona confort
                                Rectangle {
                                    x: previewBar.width * Math.max(0, Math.min(1, previewBar.preVal / 40.0))
                                    width: previewBar.width * Math.max(0, Math.min(1, (previewBar.ventVal - previewBar.preVal) / 40.0))
                                    height: parent.height
                                    color: Theme.okBorder
                                }

                                // Zona ventilación
                                Rectangle {
                                    x: previewBar.width * Math.max(0, Math.min(1, previewBar.ventVal / 40.0))
                                    width: Math.max(0, previewBar.width - x)
                                    height: parent.height
                                    color: Theme.activeEqBorder
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Text { text: "0 °C"; font.family: Theme.monoFamily; font.pixelSize: 10; color: Theme.textMuted }
                                Item { Layout.fillWidth: true }
                                Text { text: "20 °C"; font.family: Theme.monoFamily; font.pixelSize: 10; color: Theme.textMuted }
                                Item { Layout.fillWidth: true }
                                Text { text: "40 °C"; font.family: Theme.monoFamily; font.pixelSize: 10; color: Theme.textMuted }
                            }
                        }

                        // Leyenda visual compacta
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            component LegendRow: RowLayout {
                                id: lRow
                                property color swatch: Theme.primary
                                property string title: ""
                                property string rule: ""
                                Layout.fillWidth: true
                                spacing: 8
                                Rectangle { Layout.preferredWidth: 12; Layout.preferredHeight: 12; radius: 2; color: lRow.swatch }
                                Text { text: lRow.title; font.family: Theme.fontFamily; font.pixelSize: 12; font.bold: true; color: Theme.text; Layout.preferredWidth: 96 }
                                Text { text: lRow.rule; font.family: Theme.monoFamily; font.pixelSize: 12; color: Theme.textSecondary; Layout.fillWidth: true }
                            }

                            LegendRow { swatch: Theme.critBorder; title: "Calefacción"; rule: "< " + fMinHeat.text + " °C" }
                            LegendRow { swatch: Theme.warnBorder; title: "Pre-alerta"; rule: "+" + fPreMargin.text + " °C margen" }
                            LegendRow { swatch: Theme.okBorder; title: "Rango óptimo"; rule: fMinHeat.text + " – " + fVentOpen.text + " °C" }
                            LegendRow { swatch: Theme.activeEqBorder; title: "Ventilación"; rule: "> " + fVentOpen.text + " °C" }
                        }

                        Item { Layout.fillHeight: true }
                    }
                }
            }
        }
    }
}
