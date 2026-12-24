pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../theme"
import "../state"
import "../components"

// Nivel 2 (Detalle individual) para Caseta táctil (1024x600):
// Muestra TODA la información y el control táctil (>= 48px) de UN SOLO invernadero sin sobrecarga.
RowLayout {
    id: casDetail
    required property var gh

    readonly property var statusInfo: MockState.getGhStatus(casDetail.gh)
    readonly property bool climateManual: MockState.isClimateManual(casDetail.gh)
    readonly property bool hasAlarmBanner: MockState.activeAlarms.length > 0
    readonly property bool hasIrrFault: casDetail.gh.pumpFault || casDetail.gh.waterCut

    spacing: 12

    function trendIcon(tr) {
        if (tr === "bajando") return "trend-down"
        if (tr === "subiendo") return "trend-up"
        return "trend-flat"
    }

    function trendColor(tr) {
        if (tr === "bajando") return Theme.crit
        if (tr === "subiendo") return Theme.ok
        return Theme.textMuted
    }

    // =========================================================================
    // COLUMNA IZQUIERDA (~44%): Estado ambiental del invernadero seleccionado
    // =========================================================================
    Rectangle {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.preferredWidth: 92
        radius: Theme.radiusSm
        color: Theme.surfaceSubtle
        border.color: Theme.border
        border.width: 1

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: casDetail.hasAlarmBanner ? 10 : 12
            spacing: casDetail.hasAlarmBanner ? 8 : 10

            // Cabecera de recinto
            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Rectangle {
                    color: Theme.text
                    radius: 2
                    implicitHeight: 20
                    implicitWidth: cCode.implicitWidth + 10
                    Text {
                        id: cCode
                        anchors.centerIn: parent
                        text: casDetail.gh.code
                        font.family: Theme.monoFamily
                        font.pixelSize: 11
                        font.bold: true
                        color: Theme.surface
                    }
                }

                Text {
                    text: casDetail.gh.name + " · " + casDetail.gh.crop
                    font.family: Theme.fontFamily
                    font.pixelSize: 15
                    font.bold: true
                    color: Theme.text
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }

                StatusBadge {
                    text: casDetail.statusInfo.text
                    variant: casDetail.statusInfo.variant
                }
            }

            // Bloque térmico principal con rango visual
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: casDetail.hasAlarmBanner ? 82 : 96
                radius: Theme.radiusSm
                color: casDetail.gh.tempValid ? Theme.surface : Theme.sensorBg
                border.color: casDetail.gh.tempValid ? Theme.borderSubtle : Theme.sensorBorder
                border.width: 1

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 6

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        AppIcon {
                            name: casDetail.gh.tempValid ? "thermometer" : "sensor-off"
                            size: 24
                            color: !casDetail.gh.tempValid ? Theme.sensor
                                   : (casDetail.statusInfo.variant === "crit" ? Theme.crit
                                      : (casDetail.statusInfo.variant === "warn" ? Theme.warn : Theme.primary))
                        }

                        Text {
                            text: casDetail.gh.tempValid ? (casDetail.gh.temp.toFixed(1) + " °C") : "Sensor sin datos"
                            font.family: Theme.monoFamily
                            font.pixelSize: casDetail.gh.tempValid ? 28 : 17
                            font.bold: true
                            color: !casDetail.gh.tempValid ? Theme.sensor
                                   : (casDetail.statusInfo.variant === "crit" ? Theme.crit
                                      : (casDetail.statusInfo.variant === "warn" ? Theme.warn : Theme.text))
                        }

                        Item { Layout.fillWidth: true }

                        Row {
                            visible: casDetail.gh.tempValid
                            spacing: 4
                            AppIcon {
                                name: casDetail.trendIcon(casDetail.gh.trend)
                                size: 18
                                color: casDetail.trendColor(casDetail.gh.trend)
                                anchors.verticalCenter: parent.verticalCenter
                            }
                            Text {
                                text: casDetail.gh.trend === "bajando" ? "Bajando"
                                      : (casDetail.gh.trend === "subiendo" ? "Subiendo" : "Estable")
                                font.family: Theme.fontFamily
                                font.pixelSize: 12
                                font.bold: true
                                color: casDetail.trendColor(casDetail.gh.trend)
                                anchors.verticalCenter: parent.verticalCenter
                            }
                        }

                        Text {
                            visible: !casDetail.gh.tempValid
                            text: "Últ.: " + casDetail.gh.lastValidTemp.toFixed(1) + "°C (" + casDetail.gh.lastValidTime + ")"
                            font.family: Theme.monoFamily
                            font.pixelSize: 11
                            font.bold: true
                            color: Theme.sensor
                        }
                    }

                    // Barra visual de consignas térmicas (0..40 °C)
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Text {
                            text: casDetail.gh.setpoints.minHeat + "°"
                            font.family: Theme.monoFamily
                            font.pixelSize: 11
                            font.bold: true
                            color: Theme.textMuted
                        }

                        Rectangle {
                            id: cTrack
                            Layout.fillWidth: true
                            Layout.preferredHeight: 8
                            radius: 2
                            color: "#dcd6c9"

                            readonly property real minF: Math.max(0, Math.min(1, casDetail.gh.setpoints.minHeat / 40.0))
                            readonly property real maxF: Math.max(0, Math.min(1, casDetail.gh.setpoints.ventOpen / 40.0))
                            readonly property real curF: Math.max(0.02, Math.min(0.98, (casDetail.gh.tempValid ? casDetail.gh.temp : casDetail.gh.lastValidTemp) / 40.0))

                            Rectangle {
                                x: cTrack.width * cTrack.minF
                                width: Math.max(8, cTrack.width * (cTrack.maxF - cTrack.minF))
                                height: parent.height
                                color: "#a9ccb5"
                            }

                            Rectangle {
                                visible: casDetail.gh.tempValid
                                width: 10
                                height: 12
                                y: -2
                                x: cTrack.width * cTrack.curF - 5
                                radius: 2
                                color: casDetail.statusInfo.variant === "crit" ? Theme.crit
                                       : (casDetail.statusInfo.variant === "warn" ? Theme.warn : Theme.primary)
                                border.color: Theme.surface
                                border.width: 2
                            }
                        }

                        Text {
                            text: casDetail.gh.setpoints.ventOpen + "°"
                            font.family: Theme.monoFamily
                            font.pixelSize: 11
                            font.bold: true
                            color: Theme.textMuted
                        }
                    }
                }
            }

            // Rejilla 2x2 de lecturas secundarias con iconos (sin etiquetas largas)
            GridLayout {
                Layout.fillWidth: true
                columns: 2
                columnSpacing: 8
                rowSpacing: 8

                component SensorCell: Rectangle {
                    id: sc
                    property string iconName: ""
                    property color iconColor: Theme.primary
                    property string labelText: ""
                    property string valueText: ""
                    property color valueColor: Theme.text

                    Layout.fillWidth: true
                    Layout.preferredHeight: casDetail.hasAlarmBanner ? 52 : 60
                    radius: Theme.radiusSm
                    color: Theme.surface
                    border.color: Theme.borderSubtle
                    border.width: 1

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        spacing: 9

                        AppIcon {
                            name: sc.iconName
                            size: 20
                            color: sc.iconColor
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 1
                            Text {
                                text: sc.labelText
                                font.family: Theme.fontFamily
                                font.pixelSize: 10
                                font.bold: true
                                color: Theme.textMuted
                            }
                            Text {
                                text: sc.valueText
                                font.family: Theme.monoFamily
                                font.pixelSize: 15
                                font.bold: true
                                color: sc.valueColor
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                        }
                    }
                }

                SensorCell {
                    iconName: "droplet"
                    iconColor: Theme.activeEq
                    labelText: "AIRE"
                    valueText: casDetail.gh.humidity + " %"
                }

                SensorCell {
                    iconName: "sun"
                    iconColor: Theme.warn
                    labelText: "SOL"
                    valueText: casDetail.gh.radiation + " W/m²"
                }

                SensorCell {
                    iconName: "soil"
                    iconColor: Theme.primary
                    labelText: "SUELO N / S"
                    valueText: casDetail.gh.sectors[0].soilHumidity + "% / " + casDetail.gh.sectors[1].soilHumidity + "%"
                    valueColor: casDetail.gh.sectors[1].soilHumidity < 56 ? Theme.warn : Theme.text
                }

                SensorCell {
                    iconName: "clock"
                    iconColor: Theme.textSecondary
                    labelText: "ÚLT. RIEGO"
                    valueText: MockState.lastIrrigationOf(casDetail.gh)
                }
            }

            Item { Layout.fillHeight: true }

            // Acceso rápido táctil al Riego de este invernadero (>= 48px)
            Button {
                id: toIrrBtn
                Layout.fillWidth: true
                Layout.preferredHeight: Theme.touchMin
                onClicked: MockState.navigate("c05", casDetail.gh.id)

                background: Rectangle {
                    radius: Theme.radiusSm
                    color: casDetail.hasIrrFault
                           ? (toIrrBtn.down ? "#85151a" : Theme.crit)
                           : (toIrrBtn.down ? Theme.surfaceRecessed : Theme.surface)
                    border.color: casDetail.hasIrrFault ? Theme.crit : Theme.borderStrong
                    border.width: 2
                }

                contentItem: ButtonLabel {
                    iconName: casDetail.hasIrrFault ? "alert" : "droplet"
                    trailingIconName: "arrow-right"
                    text: casDetail.gh.pumpFault
                          ? "Bomba averiada · Ir a Riego"
                          : (casDetail.gh.waterCut ? "Corte de agua · Ir a Riego" : "Control de Riego")
                    fontSize: 13
                    iconSize: 16
                    spacing: 8
                    color: casDetail.hasIrrFault ? "#ffffff" : Theme.text
                    iconColor: casDetail.hasIrrFault ? "#ffffff" : Theme.activeEq
                }
            }
        }
    }

    // =========================================================================
    // COLUMNA DERECHA (~56%): Control climático táctil (>= 48px por botón)
    // =========================================================================
    Rectangle {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.preferredWidth: 118
        radius: Theme.radiusSm
        color: casDetail.climateManual ? Theme.manualBg : Theme.surfaceSubtle
        border.color: casDetail.climateManual ? Theme.manualBorder : Theme.border
        border.width: 1

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: casDetail.hasAlarmBanner ? 10 : 12
            spacing: casDetail.hasAlarmBanner ? 8 : 10

            // Cabecera de modo climático + interruptor grande
            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                AppIcon {
                    name: casDetail.climateManual ? "hand" : "auto"
                    size: 19
                    color: casDetail.climateManual ? Theme.manual : Theme.primary
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 1
                    Text {
                        Layout.fillWidth: true
                        text: casDetail.climateManual ? "CLIMA · MANUAL" : "CLIMA · AUTOMÁTICO"
                        font.family: Theme.fontFamily
                        font.pixelSize: 14
                        font.bold: true
                        color: casDetail.climateManual ? Theme.manual : Theme.text
                    }
                    Text {
                        Layout.fillWidth: true
                        text: casDetail.climateManual ? "Toque un equipo para accionar" : "Active MANUAL para intervenir"
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                        color: Theme.textSecondary
                    }
                }

                ManualSwitch {
                    checked: casDetail.climateManual
                    onToggled: MockState.setClimateMode(casDetail.gh.id, casDetail.climateManual ? "auto" : "manual")
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 1
                color: casDetail.climateManual ? Theme.manualBorder : Theme.borderSubtle
            }

            // 3 actuadores climáticos grandes y cómodos (botones >= 48px, RNF-01)
            Repeater {
                model: [
                    { key: "calefaccion", title: "Calefacción", icon: "flame" },
                    { key: "ventanas",    title: "Ventanas",    icon: "window" },
                    { key: "mallas",      title: "Mallas",      icon: "shade" }
                ]

                delegate: Rectangle {
                    id: actTile
                    required property var modelData
                    readonly property var act: casDetail.gh.actuators[actTile.modelData.key]
                    readonly property bool isOn: act.on

                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.minimumHeight: 56
                    radius: Theme.radiusSm
                    color: Theme.surface
                    border.color: actTile.isOn ? Theme.activeEqBorder : Theme.border
                    border.width: actTile.isOn ? 2 : 1

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 14
                        anchors.rightMargin: 10
                        spacing: 12

                        Rectangle {
                            Layout.preferredWidth: 40
                            Layout.preferredHeight: 40
                            radius: Theme.radiusSm
                            color: actTile.isOn ? Theme.activeEqSoft : Theme.surfaceSubtle
                            border.color: actTile.isOn ? Theme.activeEqBorder : Theme.borderSubtle
                            border.width: 1

                            AppIcon {
                                anchors.centerIn: parent
                                name: actTile.modelData.icon
                                size: 22
                                color: actTile.isOn ? Theme.activeEq : Theme.textSecondary
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2

                            Text {
                                Layout.fillWidth: true
                                text: actTile.modelData.title
                                font.family: Theme.fontFamily
                                font.pixelSize: 15
                                font.bold: true
                                color: Theme.text
                            }

                            Row {
                                Layout.fillWidth: true
                                spacing: 6
                                Rectangle {
                                    width: 8
                                    height: 8
                                    radius: 2
                                    anchors.verticalCenter: parent.verticalCenter
                                    color: actTile.isOn ? Theme.activeEq : Theme.borderStrong
                                }
                                Text {
                                    text: actTile.isOn ? actTile.act.onText : actTile.act.offText
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 12
                                    font.bold: actTile.isOn
                                    color: actTile.isOn ? Theme.activeEq : Theme.textSecondary
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                            }
                        }

                        // En Auto: badge de estado limpio
                        StatusBadge {
                            visible: !casDetail.climateManual
                            text: actTile.isOn ? "Activo" : "Auto"
                            variant: actTile.isOn ? "ok" : "neutral"
                            showDot: false
                        }

                        // En Manual: botón táctil grande >= 48px (RNF-01)
                        Button {
                            id: manActBtn
                            visible: casDetail.climateManual
                            Layout.preferredWidth: 146
                            Layout.preferredHeight: Theme.touchMin
                            onClicked: MockState.requestActuatorToggle(casDetail.gh.id, actTile.modelData.key)

                            background: Rectangle {
                                radius: Theme.radiusSm
                                color: actTile.isOn
                                       ? (manActBtn.down ? "#85151a" : Theme.crit)
                                       : (manActBtn.down ? Theme.activeEqHover : Theme.activeEq)
                            }

                            contentItem: ButtonLabel {
                                iconName: actTile.isOn ? "stop" : "play"
                                iconSize: 13
                                text: actTile.isOn ? actTile.act.offVerb : actTile.act.onVerb
                                fontSize: 14
                                spacing: 7
                                color: "#ffffff"
                            }
                        }
                    }
                }
            }
        }
    }
}
