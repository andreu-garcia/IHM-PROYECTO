pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../theme"
import "../state"
import "../components"

// C-02: Vista de Detalle y Control Remoto de Invernadero (Oficina)
ColumnLayout {
    id: detailView
    spacing: 10

    readonly property var gh: MockState.revision >= 0 ? MockState.getGh(MockState.selectedGhId) : MockState.greenhouses[0]
    readonly property var statusInfo: MockState.getGhStatus(gh)

    // Barra superior de navegación y selección de invernadero
    RowLayout {
        Layout.fillWidth: true
        spacing: 8

        Button {
            id: backBtn
            implicitHeight: 34
            leftPadding: 12
            rightPadding: 12
            onClicked: MockState.navigate("c01")

            background: Rectangle {
                radius: Theme.radiusSm
                color: backBtn.down ? Theme.surfaceRecessed : Theme.surface
                border.color: Theme.borderStrong
                border.width: 1
            }
            contentItem: Text {
                text: "Volver"
                font.family: Theme.fontFamily
                font.pixelSize: 12
                font.bold: true
                color: Theme.text
                verticalAlignment: Text.AlignVCenter
            }
        }

        Repeater {
            model: MockState.greenhouses

            delegate: Button {
                id: ghTabBtn
                required property var modelData
                readonly property bool selected: ghTabBtn.modelData.id === detailView.gh.id
                implicitHeight: 34
                leftPadding: 12
                rightPadding: 12
                onClicked: MockState.navigate("c02", ghTabBtn.modelData.id)

                background: Rectangle {
                    radius: Theme.radiusSm
                    color: ghTabBtn.selected ? Theme.primary : (ghTabBtn.hovered ? Theme.surfaceRecessed : Theme.surface)
                    border.color: ghTabBtn.selected ? Theme.primaryHover : Theme.borderStrong
                    border.width: 1
                }
                contentItem: Text {
                    text: ghTabBtn.modelData.name + " (" + ghTabBtn.modelData.crop + ")"
                    font.family: Theme.fontFamily
                    font.pixelSize: 12
                    font.bold: true
                    color: ghTabBtn.selected ? "#ffffff" : Theme.text
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }

        Item { Layout.fillWidth: true }

        StatusBadge {
            text: detailView.gh.crop + " · " + detailView.statusInfo.text
            variant: detailView.statusInfo.variant
        }

        Button {
            id: toProgBtn
            implicitHeight: 34
            leftPadding: 12
            rightPadding: 12
            onClicked: MockState.navigate("c05", detailView.gh.id)

            background: Rectangle {
                radius: Theme.radiusSm
                color: toProgBtn.down ? Theme.surfaceRecessed : Theme.surface
                border.color: Theme.borderStrong
                border.width: 1
            }
            contentItem: Text {
                text: "Programación"
                font.family: Theme.fontFamily
                font.pixelSize: 12
                font.bold: true
                color: Theme.text
                verticalAlignment: Text.AlignVCenter
            }
        }
    }

    // Aviso de seguridad de control remoto (RNF-04)
    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: 36
        radius: Theme.radiusSm
        color: Theme.primarySoft
        border.color: Theme.primaryBorder
        border.width: 1

        Rectangle {
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: 4
            color: Theme.primary
        }

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            text: "Control remoto desde oficina: cualquier accionamiento o cambio de modo solicitará confirmación por seguridad."
            font.family: Theme.fontFamily
            font.pixelSize: 12
            font.bold: true
            color: Theme.primaryHover
        }
    }

    // Cuerpo en 2 columnas a altura completa
    RowLayout {
        Layout.fillWidth: true
        Layout.fillHeight: true
        spacing: 12

        // Columna izquierda: Sensores en tiempo real + Riego por sector
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 95
            color: Theme.surface
            border.color: Theme.border
            border.width: 1
            radius: Theme.radius

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 10

                Text {
                    text: "SENSORES EN TIEMPO REAL"
                    font.family: Theme.fontFamily
                    font.pixelSize: 13
                    font.bold: true
                    font.letterSpacing: 0.4
                    color: Theme.text
                }

                Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: Theme.borderSubtle }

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
                        color: detailView.gh.tempValid ? Theme.surfaceSubtle : Theme.sensorBg
                        border.color: detailView.gh.tempValid ? Theme.borderSubtle : Theme.sensorBorder
                        border.width: 1

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 10
                            spacing: 2
                            Text {
                                text: detailView.gh.tempValid ? "TEMPERATURA" : "SENSOR SIN DATOS"
                                font.family: Theme.fontFamily
                                font.pixelSize: 10
                                font.bold: true
                                color: detailView.gh.tempValid ? Theme.textMuted : Theme.sensor
                            }
                            Text {
                                text: detailView.gh.tempValid ? (detailView.gh.temp.toFixed(1) + " °C") : "Sin lectura"
                                font.family: Theme.monoFamily
                                font.pixelSize: detailView.gh.tempValid ? 22 : 15
                                font.bold: true
                                color: detailView.gh.tempValid ? Theme.text : Theme.sensor
                            }
                            Text {
                                text: detailView.gh.tempValid
                                      ? ("Mín. calefacción: " + detailView.gh.setpoints.minHeat + " °C")
                                      : ("Última: " + detailView.gh.lastValidTemp.toFixed(1) + " °C (" + detailView.gh.lastValidTime + ")")
                                font.family: Theme.fontFamily
                                font.pixelSize: 11
                                color: Theme.textMuted
                            }
                        }
                    }

                    // Humedad aire
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 74
                        radius: Theme.radiusSm
                        color: Theme.surfaceSubtle
                        border.color: Theme.borderSubtle
                        border.width: 1

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 10
                            spacing: 2
                            Text { text: "HUMEDAD AIRE"; font.family: Theme.fontFamily; font.pixelSize: 10; font.bold: true; color: Theme.textMuted }
                            Text { text: detailView.gh.humidity + " %"; font.family: Theme.monoFamily; font.pixelSize: 22; font.bold: true; color: Theme.text }
                            Text { text: "Máx. " + detailView.gh.setpoints.maxHum + " %"; font.family: Theme.fontFamily; font.pixelSize: 11; color: Theme.textMuted }
                        }
                    }

                    // Radiación
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 74
                        radius: Theme.radiusSm
                        color: Theme.surfaceSubtle
                        border.color: Theme.borderSubtle
                        border.width: 1

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 10
                            spacing: 2
                            Text { text: "RADIACIÓN SOLAR"; font.family: Theme.fontFamily; font.pixelSize: 10; font.bold: true; color: Theme.textMuted }
                            Text { text: detailView.gh.radiation + " W/m²"; font.family: Theme.monoFamily; font.pixelSize: 20; font.bold: true; color: Theme.text }
                            Text { text: "Umbral mallas: " + detailView.gh.setpoints.shadeRad + " W/m²"; font.family: Theme.fontFamily; font.pixelSize: 11; color: Theme.textMuted }
                        }
                    }

                    // Exterior
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 74
                        radius: Theme.radiusSm
                        color: Theme.surfaceSubtle
                        border.color: Theme.borderSubtle
                        border.width: 1

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 10
                            spacing: 2
                            Text { text: "CLIMA EXTERIOR"; font.family: Theme.fontFamily; font.pixelSize: 10; font.bold: true; color: Theme.textMuted }
                            Text { text: MockState.exteriorTemp.toFixed(1) + " °C"; font.family: Theme.monoFamily; font.pixelSize: 22; font.bold: true; color: Theme.text }
                            Text { text: "Humedad " + MockState.exteriorHumidity + " %"; font.family: Theme.fontFamily; font.pixelSize: 11; color: Theme.textMuted }
                        }
                    }
                }

                // Riego por sector
                RowLayout {
                    Layout.fillWidth: true
                    Layout.topMargin: 4
                    Text {
                        text: "RIEGO POR SECTOR"
                        font.family: Theme.fontFamily
                        font.pixelSize: 13
                        font.bold: true
                        font.letterSpacing: 0.4
                        color: Theme.text
                    }
                    Item { Layout.fillWidth: true }
                    StatusBadge {
                        visible: detailView.gh.waterCut
                        text: "Corte de agua"
                        variant: "crit"
                    }
                }

                Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: Theme.borderSubtle }

                Repeater {
                    model: detailView.gh.sectors

                    delegate: Rectangle {
                        id: secBox
                        required property var modelData
                        Layout.fillWidth: true
                        Layout.preferredHeight: 84
                        radius: Theme.radiusSm
                        color: Theme.surfaceSubtle
                        border.color: Theme.border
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
                                    font.pixelSize: 14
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
                                Text {
                                    text: "Suelo " + secBox.modelData.soilHumidity + "% · Últ. " + secBox.modelData.lastIrrigation
                                    font.family: Theme.monoFamily
                                    font.pixelSize: 12
                                    color: Theme.textSecondary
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
                                    contentItem: Text {
                                        text: secBox.modelData.valveOpen ? "Parar riego" : "Regar ahora"
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 12
                                        font.bold: true
                                        color: "#ffffff"
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                    }
                                }

                                Button {
                                    id: pauseBtn
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 32
                                    onClicked: MockState.togglePauseSectorProgram(detailView.gh.id, secBox.modelData.id)

                                    background: Rectangle {
                                        radius: Theme.radiusSm
                                        color: pauseBtn.down ? Theme.surfaceRecessed : Theme.surface
                                        border.color: Theme.borderStrong
                                        border.width: 1
                                    }
                                    contentItem: Text {
                                        text: secBox.modelData.programPaused ? "Reanudar programa" : "Pausar programa"
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 12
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

                Item { Layout.fillHeight: true }
            }
        }

        // Columna derecha: Equipos (actuadores) + Actividad reciente del invernadero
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
                anchors.margins: 14
                spacing: 10

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: "EQUIPOS Y ACTUADORES"
                        font.family: Theme.fontFamily
                        font.pixelSize: 13
                        font.bold: true
                        font.letterSpacing: 0.4
                        color: Theme.text
                    }
                    Item { Layout.fillWidth: true }
                    Text {
                        text: "Automático o Manual (confirmación remota activa)"
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                        color: Theme.textMuted
                    }
                }

                Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: Theme.borderSubtle }

                // 3 actuadores climáticos
                Repeater {
                    model: ["calefaccion", "ventanas", "mallas"]

                    delegate: Rectangle {
                        id: eqRow
                        required property string modelData
                        readonly property var act: detailView.gh.actuators[eqRow.modelData]
                        readonly property bool isManual: act.mode === "manual"

                        Layout.fillWidth: true
                        Layout.preferredHeight: 56
                        radius: Theme.radiusSm
                        color: eqRow.isManual ? Theme.manualBg : Theme.surface
                        border.color: eqRow.isManual ? Theme.manualBorder : Theme.borderSubtle
                        border.width: 1

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            spacing: 10

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2
                                Text {
                                    text: eqRow.act.label
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 14
                                    font.bold: true
                                    color: Theme.text
                                }
                                RowLayout {
                                    spacing: 6
                                    Rectangle {
                                        Layout.preferredWidth: 8
                                        Layout.preferredHeight: 8
                                        radius: 1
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
                                }
                            }

                            // Selector Auto / Manual
                            Row {
                                spacing: 0

                                Button {
                                    id: autoSeg
                                    implicitHeight: 34
                                    leftPadding: 12
                                    rightPadding: 12
                                    onClicked: MockState.requestActuatorMode(detailView.gh.id, eqRow.modelData, "auto")
                                    background: Rectangle {
                                        color: !eqRow.isManual ? Theme.primary : Theme.surface
                                        border.color: !eqRow.isManual ? Theme.primaryHover : Theme.borderStrong
                                        border.width: 1
                                    }
                                    contentItem: Text {
                                        text: "Auto"
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 12
                                        font.bold: true
                                        color: !eqRow.isManual ? "#ffffff" : Theme.text
                                        verticalAlignment: Text.AlignVCenter
                                    }
                                }

                                Button {
                                    id: manSeg
                                    implicitHeight: 34
                                    leftPadding: 12
                                    rightPadding: 12
                                    onClicked: MockState.requestActuatorMode(detailView.gh.id, eqRow.modelData, "manual")
                                    background: Rectangle {
                                        color: eqRow.isManual ? Theme.manual : Theme.surface
                                        border.color: eqRow.isManual ? Theme.manual : Theme.borderStrong
                                        border.width: 1
                                    }
                                    contentItem: Text {
                                        text: "Manual"
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 12
                                        font.bold: true
                                        color: eqRow.isManual ? "#ffffff" : Theme.text
                                        verticalAlignment: Text.AlignVCenter
                                    }
                                }
                            }

                            // Botón Encender/Apagar
                            Button {
                                id: actToggleBtn
                                Layout.preferredWidth: 102
                                Layout.preferredHeight: 34
                                onClicked: MockState.requestActuatorToggle(detailView.gh.id, eqRow.modelData)

                                background: Rectangle {
                                    radius: Theme.radiusSm
                                    color: eqRow.act.on
                                           ? (actToggleBtn.down ? "#85151a" : Theme.crit)
                                           : (actToggleBtn.down ? Theme.primaryHover : Theme.primary)
                                }
                                contentItem: Text {
                                    text: eqRow.act.on ? eqRow.act.offVerb : eqRow.act.onVerb
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 12
                                    font.bold: true
                                    color: "#ffffff"
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }
                            }
                        }
                    }
                }

                // Bomba de riego (selector 3 posiciones Parada | Automático | En marcha)
                Rectangle {
                    id: pumpRow
                    readonly property var bomba: detailView.gh.actuators.bomba
                    readonly property string hoa: bomba.mode === "auto" ? "auto" : (bomba.on ? "on" : "off")
                    readonly property bool isFault: detailView.gh.pumpFault

                    Layout.fillWidth: true
                    Layout.preferredHeight: 58
                    radius: Theme.radiusSm
                    color: pumpRow.isFault ? Theme.critBg : (pumpRow.hoa !== "auto" ? Theme.manualBg : Theme.surface)
                    border.color: pumpRow.isFault ? Theme.critBorder : (pumpRow.hoa !== "auto" ? Theme.manualBorder : Theme.borderSubtle)
                    border.width: 1

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        spacing: 10

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2
                            Text {
                                text: "Bomba de riego"
                                font.family: Theme.fontFamily
                                font.pixelSize: 14
                                font.bold: true
                                color: Theme.text
                            }
                            Text {
                                text: pumpRow.isFault ? "Averiada (sin impulsión)"
                                      : (pumpRow.hoa === "on" ? "En marcha (manual)"
                                         : (pumpRow.hoa === "off" ? "Parada (bloqueo manual)"
                                            : (pumpRow.bomba.on ? "Impulsando agua (Auto)" : "En espera (Auto)")))
                                font.family: Theme.fontFamily
                                font.pixelSize: 12
                                color: pumpRow.isFault ? Theme.crit : Theme.textSecondary
                            }
                        }

                        Row {
                            spacing: 4

                            Button {
                                implicitHeight: 34
                                leftPadding: 11
                                rightPadding: 11
                                onClicked: MockState.setPumpHOA(detailView.gh.id, "off")
                                background: Rectangle {
                                    radius: Theme.radiusSm
                                    color: pumpRow.hoa === "off" ? Theme.crit : Theme.surface
                                    border.color: pumpRow.hoa === "off" ? Theme.crit : Theme.borderStrong
                                    border.width: 1
                                }
                                contentItem: Text {
                                    text: "Parada"
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 12
                                    font.bold: true
                                    color: pumpRow.hoa === "off" ? "#ffffff" : Theme.text
                                    verticalAlignment: Text.AlignVCenter
                                }
                            }

                            Button {
                                implicitHeight: 34
                                leftPadding: 11
                                rightPadding: 11
                                onClicked: MockState.setPumpHOA(detailView.gh.id, "auto")
                                background: Rectangle {
                                    radius: Theme.radiusSm
                                    color: pumpRow.hoa === "auto" ? Theme.primary : Theme.surface
                                    border.color: pumpRow.hoa === "auto" ? Theme.primaryHover : Theme.borderStrong
                                    border.width: 1
                                }
                                contentItem: Text {
                                    text: "Automático"
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 12
                                    font.bold: true
                                    color: pumpRow.hoa === "auto" ? "#ffffff" : Theme.text
                                    verticalAlignment: Text.AlignVCenter
                                }
                            }

                            Button {
                                enabled: !pumpRow.isFault
                                implicitHeight: 34
                                leftPadding: 11
                                rightPadding: 11
                                onClicked: MockState.setPumpHOA(detailView.gh.id, "on")
                                background: Rectangle {
                                    radius: Theme.radiusSm
                                    color: !parent.enabled ? Theme.surfaceRecessed
                                           : (pumpRow.hoa === "on" ? Theme.activeEq : Theme.surface)
                                    border.color: pumpRow.hoa === "on" ? Theme.activeEqHover : Theme.borderStrong
                                    border.width: 1
                                }
                                contentItem: Text {
                                    text: "En marcha"
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 12
                                    font.bold: true
                                    color: !parent.enabled ? Theme.textMuted
                                           : (pumpRow.hoa === "on" ? "#ffffff" : Theme.text)
                                    verticalAlignment: Text.AlignVCenter
                                }
                            }
                        }
                    }
                }

                // Actividad reciente de este invernadero
                Text {
                    Layout.topMargin: 4
                    text: "ACTIVIDAD RECIENTE — " + detailView.gh.name.toUpperCase()
                    font.family: Theme.fontFamily
                    font.pixelSize: 12
                    font.bold: true
                    font.letterSpacing: 0.4
                    color: Theme.text
                }

                Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: Theme.borderSubtle }

                ListView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    model: MockState.auditLog.length >= 0 ? MockState.logsForGh(detailView.gh.id) : []

                    delegate: Rectangle {
                        id: ghEvRow
                        required property var modelData
                        required property int index
                        width: ListView.view ? ListView.view.width : 400
                        height: 30
                        color: ghEvRow.index % 2 === 0 ? Theme.surface : Theme.surfaceSubtle

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 8
                            anchors.rightMargin: 8
                            spacing: 8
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
                                Layout.fillWidth: true
                                text: ghEvRow.modelData.desc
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
