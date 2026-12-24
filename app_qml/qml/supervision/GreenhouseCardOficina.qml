pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../theme"
import "../state"
import "../components"

// Tarjeta de resumen aligerada para Oficina (1920x1080):
// Reduce drásticamente el texto y muestra solo variables esenciales + iconos por excepción.
Rectangle {
    id: card
    required property var gh

    readonly property var statusInfo: MockState.getGhStatus(card.gh)
    readonly property bool anyManual: MockState.isAnyManual(card.gh)
    readonly property color spineColor: {
        if (statusInfo.variant === "crit") return Theme.crit
        if (statusInfo.variant === "sensor") return Theme.sensor
        if (statusInfo.variant === "warn") return Theme.warn
        return Theme.ok
    }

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

    color: Theme.surface
    border.color: statusInfo.variant === "crit" ? Theme.critBorder : Theme.border
    border.width: statusInfo.variant === "crit" ? 2 : 1
    radius: Theme.radius
    clip: true

    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        height: 4
        color: card.spineColor
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.topMargin: 4
        spacing: 0

        // Cabecera limpia
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 54
            color: Theme.surfaceSubtle

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 8

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    RowLayout {
                        spacing: 6
                        Rectangle {
                            color: Theme.text
                            radius: 2
                            implicitHeight: 18
                            implicitWidth: codeLbl.implicitWidth + 8
                            Text {
                                id: codeLbl
                                anchors.centerIn: parent
                                text: card.gh.code
                                font.family: Theme.monoFamily
                                font.pixelSize: 10
                                font.bold: true
                                color: Theme.surface
                            }
                        }
                        Text {
                            text: card.gh.name
                            font.family: Theme.fontFamily
                            font.pixelSize: 15
                            font.bold: true
                            color: Theme.text
                        }
                    }

                    Text {
                        text: card.gh.crop
                        font.family: Theme.fontFamily
                        font.pixelSize: 12
                        color: Theme.textMuted
                    }
                }

                // Por excepción: solo mostramos badge Manual si realmente hay algo en Manual
                StatusBadge {
                    visible: card.anyManual
                    text: "Manual"
                    variant: "manual"
                }

                StatusBadge {
                    text: card.statusInfo.text
                    variant: card.statusInfo.variant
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

        // Cuerpo conciso (3 bloques bien agrupados por Proximidad)
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.margins: 10
            spacing: 8

            // 1) Bloque térmico + barra visual de rango óptimo
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 76
                radius: Theme.radiusSm
                color: card.gh.tempValid ? Theme.surfaceSubtle : Theme.sensorBg
                border.color: card.gh.tempValid ? Theme.borderSubtle : Theme.sensorBorder
                border.width: 1

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 6

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        AppIcon {
                            name: card.gh.tempValid ? "thermometer" : "sensor-off"
                            size: 22
                            color: !card.gh.tempValid ? Theme.sensor
                                   : (card.statusInfo.variant === "crit" ? Theme.crit
                                      : (card.statusInfo.variant === "warn" ? Theme.warn : Theme.primary))
                        }

                        Text {
                            text: card.gh.tempValid ? (card.gh.temp.toFixed(1) + " °C") : "Sin lectura"
                            font.family: Theme.monoFamily
                            font.pixelSize: card.gh.tempValid ? 25 : 16
                            font.bold: true
                            color: !card.gh.tempValid ? Theme.sensor
                                   : (card.statusInfo.variant === "crit" ? Theme.crit
                                      : (card.statusInfo.variant === "warn" ? Theme.warn : Theme.text))
                        }

                        Item { Layout.fillWidth: true }

                        Row {
                            visible: card.gh.tempValid
                            spacing: 4
                            AppIcon {
                                name: card.trendIcon(card.gh.trend)
                                size: 17
                                color: card.trendColor(card.gh.trend)
                                anchors.verticalCenter: parent.verticalCenter
                            }
                            Text {
                                text: card.gh.trend === "bajando" ? "Bajando"
                                      : (card.gh.trend === "subiendo" ? "Subiendo" : "Estable")
                                font.family: Theme.fontFamily
                                font.pixelSize: 11
                                font.bold: true
                                color: card.trendColor(card.gh.trend)
                                anchors.verticalCenter: parent.verticalCenter
                            }
                        }

                        Text {
                            visible: !card.gh.tempValid
                            text: card.gh.lastValidTemp.toFixed(1) + "°C (" + card.gh.lastValidTime + ")"
                            font.family: Theme.monoFamily
                            font.pixelSize: 11
                            font.bold: true
                            color: Theme.sensor
                        }
                    }

                    // Barra visual limpia (solo extremos numéricos)
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6

                        Text {
                            text: card.gh.setpoints.minHeat + "°"
                            font.family: Theme.monoFamily
                            font.pixelSize: 10
                            font.bold: true
                            color: Theme.textMuted
                        }

                        Rectangle {
                            id: rangeTrack
                            Layout.fillWidth: true
                            Layout.preferredHeight: 7
                            radius: 2
                            color: "#dcd6c9"

                            readonly property real minFrac: Math.max(0, Math.min(1, card.gh.setpoints.minHeat / 40.0))
                            readonly property real maxFrac: Math.max(0, Math.min(1, card.gh.setpoints.ventOpen / 40.0))
                            readonly property real curFrac: Math.max(0.02, Math.min(0.98, (card.gh.tempValid ? card.gh.temp : card.gh.lastValidTemp) / 40.0))

                            Rectangle {
                                x: rangeTrack.width * rangeTrack.minFrac
                                width: Math.max(8, rangeTrack.width * (rangeTrack.maxFrac - rangeTrack.minFrac))
                                height: parent.height
                                color: "#a9ccb5"
                            }

                            Rectangle {
                                visible: card.gh.tempValid
                                width: 10
                                height: 11
                                y: -2
                                x: rangeTrack.width * rangeTrack.curFrac - 5
                                radius: 2
                                color: card.statusInfo.variant === "crit" ? Theme.crit
                                       : (card.statusInfo.variant === "warn" ? Theme.warn : Theme.primary)
                                border.color: Theme.surface
                                border.width: 2
                            }
                        }

                        Text {
                            text: card.gh.setpoints.ventOpen + "°"
                            font.family: Theme.monoFamily
                            font.pixelSize: 10
                            font.bold: true
                            color: Theme.textMuted
                        }
                    }
                }
            }

            // 2) Tira de 3 métricas icónicas (reemplaza 4 cajas de texto + sparkline)
            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                component MiniMetric: Rectangle {
                    id: mm
                    property string iconName: ""
                    property color iconCol: Theme.primary
                    property string valText: ""
                    property color valCol: Theme.text
                    Layout.fillWidth: true
                    Layout.preferredHeight: 38
                    radius: Theme.radiusSm
                    color: Theme.surfaceSubtle
                    border.color: Theme.borderSubtle
                    border.width: 1

                    Row {
                        anchors.centerIn: parent
                        spacing: 5
                        AppIcon { name: mm.iconName; size: 15; color: mm.iconCol; anchors.verticalCenter: parent.verticalCenter }
                        Text {
                            text: mm.valText
                            font.family: Theme.monoFamily
                            font.pixelSize: 12
                            font.bold: true
                            color: mm.valCol
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }

                MiniMetric { iconName: "droplet"; iconCol: Theme.activeEq; valText: card.gh.humidity + "%" }
                MiniMetric {
                    iconName: "soil"
                    iconCol: Theme.primary
                    valText: card.gh.sectors[0].soilHumidity + "/" + card.gh.sectors[1].soilHumidity + "%"
                    valCol: card.gh.sectors[1].soilHumidity < 56 ? Theme.warn : Theme.text
                }
                MiniMetric { iconName: "sun"; iconCol: Theme.warn; valText: card.gh.radiation + " W" }
            }

            // 3) Tira icónica compacta de los 4 actuadores (diseño por excepción)
            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                Repeater {
                    model: [
                        { key: "calefaccion", icon: "flame",  tip: "Calef." },
                        { key: "ventanas",    icon: "window", tip: "Vent." },
                        { key: "mallas",      icon: "shade",  tip: "Malla" },
                        { key: "bomba",       icon: "pump",   tip: "Bomba" }
                    ]

                    delegate: Rectangle {
                        id: actChip
                        required property var modelData
                        readonly property var act: card.gh.actuators[actChip.modelData.key]
                        readonly property bool isFault: actChip.modelData.key === "bomba" && card.gh.pumpFault
                        readonly property bool isManual: act.mode === "manual"
                        readonly property bool isOn: act.on

                        Layout.fillWidth: true
                        Layout.preferredHeight: 36
                        radius: Theme.radiusSm
                        color: actChip.isFault ? Theme.critBg
                               : (actChip.isManual ? Theme.manualBg
                                  : (actChip.isOn ? Theme.activeEqSoft : Theme.surfaceSubtle))
                        border.color: actChip.isFault ? Theme.critBorder
                                      : (actChip.isManual ? Theme.manualBorder
                                         : (actChip.isOn ? Theme.activeEqBorder : Theme.borderSubtle))
                        border.width: 1

                        Row {
                            anchors.centerIn: parent
                            spacing: 4

                            AppIcon {
                                name: actChip.modelData.icon
                                size: 15
                                color: actChip.isFault ? Theme.crit
                                       : (actChip.isManual ? Theme.manual
                                          : (actChip.isOn ? Theme.activeEq : Theme.textMuted))
                                anchors.verticalCenter: parent.verticalCenter
                            }

                            Text {
                                text: actChip.isFault ? "ERR"
                                      : (actChip.isManual ? (actChip.isOn ? "ON·M" : "M")
                                         : (actChip.isOn ? "ON" : "OFF"))
                                font.family: Theme.monoFamily
                                font.pixelSize: 10
                                font.bold: true
                                color: actChip.isFault ? Theme.crit
                                       : (actChip.isManual ? Theme.manual
                                          : (actChip.isOn ? Theme.activeEq : Theme.textMuted))
                                anchors.verticalCenter: parent.verticalCenter
                            }
                        }
                    }
                }
            }

            Item { Layout.fillHeight: true }
        }

        // Pie de acciones con iconos claros
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 44
            color: Theme.surfaceSubtle

            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                height: 1
                color: Theme.borderSubtle
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 10
                spacing: 6

                Button {
                    id: ctrlBtn
                    Layout.fillWidth: true
                    Layout.preferredHeight: 32
                    onClicked: MockState.navigate("c02", card.gh.id)

                    background: Rectangle {
                        radius: Theme.radiusSm
                        color: ctrlBtn.down ? Theme.primaryHover : Theme.primary
                    }
                    contentItem: ButtonLabel {
                        iconName: "sliders"
                        iconSize: 14
                        text: "Detalle"
                        fontSize: 12
                        color: "#ffffff"
                    }
                }

                Button {
                    id: trBtn
                    Layout.preferredHeight: 32
                    leftPadding: 10
                    rightPadding: 10
                    onClicked: MockState.navigate("c04", card.gh.id)

                    background: Rectangle {
                        radius: Theme.radiusSm
                        color: trBtn.down ? Theme.surfaceRecessed : Theme.surface
                        border.color: Theme.borderStrong
                        border.width: 1
                    }
                    contentItem: ButtonLabel {
                        iconName: "chart"
                        iconSize: 14
                        text: "Gráfica"
                        fontSize: 11
                        spacing: 5
                        color: Theme.text
                    }
                }

                Button {
                    id: progBtn
                    Layout.preferredHeight: 32
                    leftPadding: 10
                    rightPadding: 10
                    onClicked: MockState.navigate("c05", card.gh.id)

                    background: Rectangle {
                        radius: Theme.radiusSm
                        color: progBtn.down ? Theme.surfaceRecessed : Theme.surface
                        border.color: Theme.borderStrong
                        border.width: 1
                    }
                    contentItem: ButtonLabel {
                        iconName: "calendar"
                        iconSize: 14
                        text: "Riego"
                        fontSize: 11
                        spacing: 5
                        color: Theme.text
                    }
                }
            }
        }
    }
}
