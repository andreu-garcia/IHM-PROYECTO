pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../theme"
import "../state"
import "../components"

// C-05: Riego (Caseta 1024x600) / Programación de Riego y Clima (Oficina 1920x1080)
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
        if (gh.pumpFault) return "Averiada (sin impulsión)"
        if (hoaState === "on") return "En marcha (forzada manual)"
        if (hoaState === "off") return "Parada (bloqueo manual)"
        if (bomba.on) return "Impulsando agua (Automático)"
        return "En espera (Automático)"
    }

    function sectorScheduleSummary(sec) {
        if (!sec.cycles || sec.cycles.length === 0) return "Sin riegos programados"
        var parts = []
        for (var i = 0; i < sec.cycles.length; ++i) {
            parts.push(sec.cycles[i].start + " (" + sec.cycles[i].duration + " min)")
        }
        return parts.join(" · ")
    }

    // =========================================================================
    // PESTAÑAS DE CARPETA A ANCHO COMPLETO (Invernadero 1 | 2 | 3)
    // =========================================================================
    RowLayout {
        Layout.fillWidth: true
        Layout.fillHeight: false
        readonly property int tabH: MockState.isCaseta ? (progView.hasAlarmBanner ? 44 : 48) : 44
        Layout.preferredHeight: tabH
        Layout.minimumHeight: tabH
        Layout.maximumHeight: tabH
        spacing: 4
        z: 2

        Repeater {
            model: MockState.greenhouses

            delegate: Button {
                id: fTab
                required property var modelData
                readonly property bool isAct: fTab.modelData.id === progView.gh.id
                readonly property bool hasFault: fTab.modelData.pumpFault || fTab.modelData.waterCut

                Layout.fillWidth: true
                Layout.fillHeight: true
                onClicked: MockState.navigate("c05", fTab.modelData.id)

                background: Rectangle {
                    color: fTab.isAct ? Theme.surface : Theme.surfaceRecessed
                    border.color: fTab.isAct ? Theme.borderStrong : Theme.border
                    border.width: 1
                    radius: Theme.radius

                    // Oculta el borde inferior de la pestaña activa para fundirla con el cuerpo de carpeta
                    Rectangle {
                        visible: fTab.isAct
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        anchors.leftMargin: 1
                        anchors.rightMargin: 1
                        height: 4
                        color: Theme.surface
                    }

                    Rectangle {
                        visible: fTab.isAct
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        height: 3
                        color: Theme.primary
                    }
                }

                contentItem: Row {
                    anchors.centerIn: parent
                    spacing: 8

                    Rectangle {
                        visible: fTab.hasFault
                        width: 8
                        height: 8
                        radius: 1
                        anchors.verticalCenter: parent.verticalCenter
                        color: Theme.crit
                    }

                    Text {
                        text: fTab.modelData.name
                        font.family: Theme.fontFamily
                        font.pixelSize: MockState.isCaseta ? 14 : 13
                        font.bold: true
                        color: fTab.isAct ? Theme.text : Theme.textSecondary
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Rectangle {
                        radius: 2
                        implicitHeight: 20
                        implicitWidth: cropLbl.implicitWidth + 10
                        anchors.verticalCenter: parent.verticalCenter
                        color: fTab.isAct ? Theme.primarySoft : Theme.surfaceSubtle
                        border.color: fTab.isAct ? Theme.primaryBorder : Theme.borderSubtle
                        border.width: 1

                        Text {
                            id: cropLbl
                            anchors.centerIn: parent
                            text: fTab.modelData.crop
                            font.family: Theme.fontFamily
                            font.pixelSize: 11
                            font.bold: true
                            color: fTab.isAct ? Theme.primary : Theme.textMuted
                        }
                    }
                }
            }
        }
    }

    // =========================================================================
    // CUERPO DE LA CARPETA (adaptado a Caseta vs Oficina)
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
        // CASETA (1024x600): Bomba HOA + 2 sectores grandes en paralelo (0 scroll)
        // ---------------------------------------------------------------------
        ColumnLayout {
            visible: MockState.isCaseta
            anchors.fill: parent
            anchors.margins: progView.hasAlarmBanner ? 10 : 14
            spacing: progView.hasAlarmBanner ? 10 : 12

            // Panel de bomba de riego HOA
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: progView.hasAlarmBanner ? 74 : 82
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

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 4

                        RowLayout {
                            spacing: 8
                            Text {
                                text: "Bomba de riego"
                                font.family: Theme.fontFamily
                                font.pixelSize: 16
                                font.bold: true
                                color: Theme.text
                            }
                            StatusBadge {
                                visible: progView.gh.waterCut
                                text: "Corte de agua"
                                variant: "crit"
                            }
                            StatusBadge {
                                visible: progView.gh.pumpFault
                                text: "Averiada"
                                variant: "crit"
                            }
                        }

                        RowLayout {
                            spacing: 7
                            Rectangle {
                                Layout.preferredWidth: 9
                                Layout.preferredHeight: 9
                                radius: 1
                                color: progView.gh.pumpFault ? Theme.crit
                                       : (progView.bomba.on ? Theme.activeEq : Theme.borderStrong)
                            }
                            Text {
                                text: progView.pumpStatusLabel()
                                font.family: Theme.fontFamily
                                font.pixelSize: 13
                                font.bold: true
                                color: progView.gh.pumpFault ? Theme.crit : Theme.textSecondary
                            }
                        }
                    }

                    PumpSelectorHOA {
                        Layout.preferredWidth: 370
                        stateKey: progView.hoaState
                        faultBlocked: progView.gh.pumpFault
                        buttonHeight: progView.hasAlarmBanner ? 44 : Theme.touchMin
                        onChoiceSelected: function(choice) {
                            MockState.setPumpHOA(progView.gh.id, choice)
                        }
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
                        border.width: 1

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
                                StatusBadge {
                                    visible: cSecCard.modelData.valveOpen
                                    text: "Regando"
                                    variant: "ok"
                                }
                                StatusBadge {
                                    text: cSecCard.modelData.programPaused ? "Pausado" : "Programa activo"
                                    variant: cSecCard.modelData.programPaused ? "warn" : "neutral"
                                    showDot: false
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8

                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: progView.hasAlarmBanner ? 58 : 66
                                    radius: Theme.radiusSm
                                    color: Theme.surface
                                    border.color: Theme.borderSubtle
                                    border.width: 1

                                    ColumnLayout {
                                        anchors.centerIn: parent
                                        spacing: 2
                                        Text {
                                            Layout.alignment: Qt.AlignHCenter
                                            text: "HUMEDAD SUELO"
                                            font.family: Theme.fontFamily
                                            font.pixelSize: 10
                                            font.bold: true
                                            color: Theme.textMuted
                                        }
                                        Text {
                                            Layout.alignment: Qt.AlignHCenter
                                            text: cSecCard.modelData.soilHumidity + " %"
                                            font.family: Theme.monoFamily
                                            font.pixelSize: 22
                                            font.bold: true
                                            color: cSecCard.modelData.soilHumidity < 56 ? Theme.warn : Theme.text
                                        }
                                    }
                                }

                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: progView.hasAlarmBanner ? 58 : 66
                                    radius: Theme.radiusSm
                                    color: Theme.surface
                                    border.color: Theme.borderSubtle
                                    border.width: 1

                                    ColumnLayout {
                                        anchors.centerIn: parent
                                        spacing: 2
                                        Text {
                                            Layout.alignment: Qt.AlignHCenter
                                            text: "ÚLTIMO RIEGO"
                                            font.family: Theme.fontFamily
                                            font.pixelSize: 10
                                            font.bold: true
                                            color: Theme.textMuted
                                        }
                                        Text {
                                            Layout.alignment: Qt.AlignHCenter
                                            text: cSecCard.modelData.lastIrrigation
                                            font.family: Theme.monoFamily
                                            font.pixelSize: 22
                                            font.bold: true
                                            color: Theme.text
                                        }
                                    }
                                }
                            }

                            Text {
                                Layout.fillWidth: true
                                text: "Programado hoy: " + progView.sectorScheduleSummary(cSecCard.modelData)
                                font.family: Theme.fontFamily
                                font.pixelSize: 13
                                color: Theme.textSecondary
                                elide: Text.ElideRight
                            }

                            Item { Layout.fillHeight: true }

                            Button {
                                id: cIrrBtn
                                Layout.fillWidth: true
                                Layout.preferredHeight: progView.hasAlarmBanner ? 44 : 50
                                onClicked: MockState.forceQuickIrrigation(progView.gh.id, cSecCard.modelData.id)

                                background: Rectangle {
                                    radius: Theme.radiusSm
                                    color: cSecCard.modelData.valveOpen
                                           ? (cIrrBtn.down ? "#85151a" : Theme.crit)
                                           : (cIrrBtn.down ? Theme.primaryHover : Theme.ok)
                                }
                                contentItem: Text {
                                    text: cSecCard.modelData.valveOpen ? "Parar riego" : "Regar ahora"
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 14
                                    font.bold: true
                                    color: "#ffffff"
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }
                            }

                            Button {
                                id: cPauseBtn
                                Layout.fillWidth: true
                                Layout.preferredHeight: progView.hasAlarmBanner ? 42 : 48
                                onClicked: MockState.togglePauseSectorProgram(progView.gh.id, cSecCard.modelData.id)

                                background: Rectangle {
                                    radius: Theme.radiusSm
                                    color: cPauseBtn.down ? Theme.surfaceRecessed : Theme.surface
                                    border.color: Theme.borderStrong
                                    border.width: 2
                                }
                                contentItem: Text {
                                    text: cSecCard.modelData.programPaused ? "Reanudar programa" : "Pausar programa"
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 13
                                    font.bold: true
                                    color: Theme.text
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }
                            }
                        }
                    }
                }
            }
        }

        // ---------------------------------------------------------------------
        // OFICINA (1920x1080): Programación de riego + Cronograma 24h | Consignas climáticas
        // ---------------------------------------------------------------------
        RowLayout {
            visible: !MockState.isCaseta
            anchors.fill: parent
            anchors.margins: 14
            spacing: 14

            // Columna izquierda: Cronograma 24h + Ciclos por sector + Formulario nuevo ciclo
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: 130
                color: Theme.surface
                border.color: Theme.border
                border.width: 1
                radius: Theme.radius

                Flickable {
                    anchors.fill: parent
                    anchors.margins: 14
                    contentHeight: leftCol.implicitHeight
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    ColumnLayout {
                        id: leftCol
                        width: parent.width
                        spacing: 10

                        RowLayout {
                            Layout.fillWidth: true
                            Text {
                                text: "PROGRAMACIÓN DE RIEGO — " + progView.gh.name.toUpperCase()
                                font.family: Theme.fontFamily
                                font.pixelSize: 13
                                font.bold: true
                                font.letterSpacing: 0.4
                                color: Theme.text
                            }
                            Item { Layout.fillWidth: true }
                            Text {
                                text: "Bomba única · Validación anti-solapamiento"
                                font.family: Theme.fontFamily
                                font.pixelSize: 11
                                color: Theme.textMuted
                            }
                        }

                        Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: Theme.borderSubtle }

                        // Línea temporal 24h
                        IrrigationTimeline24h {
                            Layout.fillWidth: true
                            highlightGhId: progView.gh.id
                        }

                        // Sectores y ciclos activos
                        Repeater {
                            model: progView.gh.sectors

                            delegate: Rectangle {
                                id: ofSecBlock
                                required property var modelData
                                Layout.fillWidth: true
                                implicitHeight: ofSecCol.implicitHeight + 18
                                radius: Theme.radiusSm
                                color: Theme.surfaceSubtle
                                border.color: Theme.borderSubtle
                                border.width: 1

                                ColumnLayout {
                                    id: ofSecCol
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    anchors.top: parent.top
                                    anchors.margins: 9
                                    spacing: 6

                                    RowLayout {
                                        Layout.fillWidth: true
                                        spacing: 6
                                        Text {
                                            text: "Sector " + ofSecBlock.modelData.id
                                            font.family: Theme.fontFamily
                                            font.pixelSize: 14
                                            font.bold: true
                                            color: Theme.text
                                        }
                                        StatusBadge {
                                            text: ofSecBlock.modelData.programPaused ? "Pausado" : "Activo"
                                            variant: ofSecBlock.modelData.programPaused ? "warn" : "ok"
                                            showDot: false
                                        }
                                        Item { Layout.fillWidth: true }
                                        Button {
                                            implicitHeight: 28
                                            leftPadding: 10
                                            rightPadding: 10
                                            onClicked: MockState.togglePauseSectorProgram(progView.gh.id, ofSecBlock.modelData.id)
                                            background: Rectangle {
                                                radius: Theme.radiusSm
                                                color: Theme.surface
                                                border.color: Theme.borderStrong
                                                border.width: 1
                                            }
                                            contentItem: Text {
                                                text: ofSecBlock.modelData.programPaused ? "Reanudar" : "Pausar"
                                                font.family: Theme.fontFamily
                                                font.pixelSize: 11
                                                font.bold: true
                                                color: Theme.text
                                                verticalAlignment: Text.AlignVCenter
                                            }
                                        }
                                        Button {
                                            implicitHeight: 28
                                            leftPadding: 10
                                            rightPadding: 10
                                            onClicked: MockState.forceQuickIrrigation(progView.gh.id, ofSecBlock.modelData.id)
                                            background: Rectangle {
                                                radius: Theme.radiusSm
                                                color: ofSecBlock.modelData.valveOpen ? Theme.crit : Theme.ok
                                            }
                                            contentItem: Text {
                                                text: ofSecBlock.modelData.valveOpen ? "Parar" : "Regar ahora"
                                                font.family: Theme.fontFamily
                                                font.pixelSize: 11
                                                font.bold: true
                                                color: "#ffffff"
                                                verticalAlignment: Text.AlignVCenter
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

                                    Repeater {
                                        model: ofSecBlock.modelData.cycles

                                        delegate: Rectangle {
                                            id: cyRow
                                            required property var modelData
                                            Layout.fillWidth: true
                                            Layout.preferredHeight: 42
                                            radius: Theme.radiusSm
                                            color: Theme.surface
                                            border.color: Theme.borderSubtle
                                            border.width: 1

                                            RowLayout {
                                                anchors.fill: parent
                                                anchors.leftMargin: 10
                                                anchors.rightMargin: 8
                                                spacing: 8

                                                ColumnLayout {
                                                    Layout.fillWidth: true
                                                    spacing: 1
                                                    Text {
                                                        text: cyRow.modelData.start + " · " + cyRow.modelData.duration + " min · " + cyRow.modelData.days
                                                        font.family: Theme.monoFamily
                                                        font.pixelSize: 12
                                                        font.bold: true
                                                        color: Theme.text
                                                    }
                                                    Text {
                                                        text: "Condición: humedad suelo < " + cyRow.modelData.maxHum + "%"
                                                        font.family: Theme.fontFamily
                                                        font.pixelSize: 11
                                                        color: Theme.textMuted
                                                    }
                                                }

                                                Button {
                                                    implicitHeight: 28
                                                    leftPadding: 10
                                                    rightPadding: 10
                                                    onClicked: MockState.deleteIrrigationCycle(progView.gh.id, ofSecBlock.modelData.id, cyRow.modelData.id)
                                                    background: Rectangle {
                                                        radius: Theme.radiusSm
                                                        color: Theme.critBg
                                                        border.color: Theme.critBorder
                                                        border.width: 1
                                                    }
                                                    contentItem: Text {
                                                        text: "Eliminar"
                                                        font.family: Theme.fontFamily
                                                        font.pixelSize: 11
                                                        font.bold: true
                                                        color: Theme.crit
                                                        verticalAlignment: Text.AlignVCenter
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        // Formulario para añadir nuevo ciclo
                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: formCol.implicitHeight + 20
                            radius: Theme.radiusSm
                            color: Theme.surfaceSubtle
                            border.color: Theme.border
                            border.width: 1

                            ColumnLayout {
                                id: formCol
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.top: parent.top
                                anchors.margins: 10
                                spacing: 8

                                Text {
                                    text: "AÑADIR NUEVO CICLO DE RIEGO"
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 12
                                    font.bold: true
                                    color: Theme.text
                                }

                                GridLayout {
                                    Layout.fillWidth: true
                                    columns: 2
                                    columnSpacing: 10
                                    rowSpacing: 8

                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 3
                                        Text { text: "Sector"; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: true; color: Theme.textSecondary }
                                        ComboBox {
                                            id: fSector
                                            Layout.fillWidth: true
                                            Layout.preferredHeight: 34
                                            model: ["Norte", "Sur"]
                                        }
                                    }

                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 3
                                        Text { text: "Hora de inicio (HH:MM)"; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: true; color: Theme.textSecondary }
                                        TextField {
                                            id: fStart
                                            Layout.fillWidth: true
                                            Layout.preferredHeight: 34
                                            text: "18:30"
                                            font.family: Theme.monoFamily
                                            font.pixelSize: 13
                                        }
                                    }

                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 3
                                        Text { text: "Duración (min)"; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: true; color: Theme.textSecondary }
                                        TextField {
                                            id: fDur
                                            Layout.fillWidth: true
                                            Layout.preferredHeight: 34
                                            text: "15"
                                            font.family: Theme.monoFamily
                                            font.pixelSize: 13
                                        }
                                    }

                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 3
                                        Text { text: "Regar solo si suelo < (%)"; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: true; color: Theme.textSecondary }
                                        TextField {
                                            id: fMaxHum
                                            Layout.fillWidth: true
                                            Layout.preferredHeight: 34
                                            text: "65"
                                            font.family: Theme.monoFamily
                                            font.pixelSize: 13
                                        }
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
                                    Layout.preferredHeight: 36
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
                                    contentItem: Text {
                                        text: "Validar y añadir ciclo de riego"
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 13
                                        font.bold: true
                                        color: "#ffffff"
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                    }
                                }
                            }
                        }
                    }

                    ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
                }
            }

            // Columna derecha: Consignas climáticas del invernadero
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
                    anchors.margins: 14
                    spacing: 10

                    Text {
                        text: "CONSIGNAS CLIMÁTICAS — " + progView.gh.name.toUpperCase()
                        font.family: Theme.fontFamily
                        font.pixelSize: 13
                        font.bold: true
                        font.letterSpacing: 0.4
                        color: Theme.text
                    }

                    Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: Theme.borderSubtle }

                    Text {
                        Layout.fillWidth: true
                        wrapMode: Text.WordWrap
                        text: "Ajuste los umbrales de automatización para " + progView.gh.crop + ". Los cambios se aplican únicamente a este invernadero tras confirmación."
                        font.family: Theme.fontFamily
                        font.pixelSize: 12
                        color: Theme.textSecondary
                    }

                    GridLayout {
                        Layout.fillWidth: true
                        columns: 2
                        columnSpacing: 10
                        rowSpacing: 10

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 3
                            Text { text: "Calefacción mín. (°C)"; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: true; color: Theme.textSecondary }
                            TextField { id: fMinHeat; Layout.fillWidth: true; Layout.preferredHeight: 36; font.family: Theme.monoFamily; font.pixelSize: 13 }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 3
                            Text { text: "Margen pre-alerta (°C)"; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: true; color: Theme.textSecondary }
                            TextField { id: fPreMargin; Layout.fillWidth: true; Layout.preferredHeight: 36; font.family: Theme.monoFamily; font.pixelSize: 13 }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 3
                            Text { text: "Apertura ventanas (°C)"; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: true; color: Theme.textSecondary }
                            TextField { id: fVentOpen; Layout.fillWidth: true; Layout.preferredHeight: 36; font.family: Theme.monoFamily; font.pixelSize: 13 }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 3
                            Text { text: "Mallas radiación (W/m²)"; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: true; color: Theme.textSecondary }
                            TextField { id: fShadeRad; Layout.fillWidth: true; Layout.preferredHeight: 36; font.family: Theme.monoFamily; font.pixelSize: 13 }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.columnSpan: 2
                            spacing: 3
                            Text { text: "Humedad relativa máxima aire (%)"; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: true; color: Theme.textSecondary }
                            TextField { id: fMaxHumAir; Layout.fillWidth: true; Layout.preferredHeight: 36; font.family: Theme.monoFamily; font.pixelSize: 13 }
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
                        Layout.preferredHeight: 38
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
                        contentItem: Text {
                            text: "Guardar consignas climáticas"
                            font.family: Theme.fontFamily
                            font.pixelSize: 13
                            font.bold: true
                            color: "#ffffff"
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                    }

                    Item { Layout.fillHeight: true }
                }
            }
        }
    }
}
