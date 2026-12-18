pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../theme"
import "../state"
import "../components"
import "../trends"

// Tarjeta técnica de invernadero para Oficina (1920x1080)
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

    color: Theme.surface
    border.color: statusInfo.variant === "crit" ? Theme.critBorder : Theme.border
    border.width: 1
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

        // Cabecera
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 62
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
                            font.pixelSize: 16
                            font.bold: true
                            color: Theme.text
                        }
                    }

                    Text {
                        text: "Cultivo: " + card.gh.crop + " · Radiación " + card.gh.radiation + " W/m²"
                        font.family: Theme.fontFamily
                        font.pixelSize: 12
                        color: Theme.textMuted
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                }

                ColumnLayout {
                    spacing: 4
                    StatusBadge {
                        Layout.alignment: Qt.AlignRight
                        text: card.statusInfo.text
                        variant: card.statusInfo.variant
                    }
                    StatusBadge {
                        Layout.alignment: Qt.AlignRight
                        text: card.anyManual ? "Manual" : "Automático"
                        variant: card.anyManual ? "manual" : "neutral"
                        showDot: false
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

        // Cuerpo técnico
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.margins: 12
            spacing: 9

            // Bloque temperatura o sensor sin datos
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 62
                radius: Theme.radiusSm
                color: card.gh.tempValid ? Theme.surfaceSubtle : Theme.sensorBg
                border.color: card.gh.tempValid ? Theme.borderSubtle : Theme.sensorBorder
                border.width: 1

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    spacing: 8

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 1

                        Text {
                            text: card.gh.tempValid ? "TEMPERATURA INTERIOR" : "SENSOR SIN DATOS"
                            font.family: Theme.fontFamily
                            font.pixelSize: 10
                            font.bold: true
                            font.letterSpacing: 0.4
                            color: card.gh.tempValid ? Theme.textMuted : Theme.sensor
                        }

                        Text {
                            visible: card.gh.tempValid
                            text: card.gh.temp.toFixed(1) + " °C"
                            font.family: Theme.monoFamily
                            font.pixelSize: 26
                            font.bold: true
                            color: card.statusInfo.variant === "crit" ? Theme.crit
                                   : (card.statusInfo.variant === "warn" ? Theme.warn : Theme.text)
                        }

                        Text {
                            visible: !card.gh.tempValid
                            text: "Última lectura: " + card.gh.lastValidTemp.toFixed(1) + " °C (" + card.gh.lastValidTime + ")"
                            font.family: Theme.monoFamily
                            font.pixelSize: 12
                            font.bold: true
                            color: Theme.sensor
                        }
                    }

                    Rectangle {
                        visible: card.gh.tempValid
                        radius: 2
                        implicitHeight: 24
                        implicitWidth: trOfTxt.implicitWidth + 14
                        color: card.gh.trend === "bajando" ? Theme.critBg
                               : (card.gh.trend === "subiendo" ? Theme.okBg : Theme.surface)
                        border.color: card.gh.trend === "bajando" ? Theme.critBorder
                                      : (card.gh.trend === "subiendo" ? Theme.okBorder : Theme.border)
                        border.width: 1

                        Text {
                            id: trOfTxt
                            anchors.centerIn: parent
                            text: card.gh.trend === "bajando" ? "Bajando"
                                  : (card.gh.trend === "subiendo" ? "Subiendo" : "Estable")
                            font.family: Theme.fontFamily
                            font.pixelSize: 12
                            font.bold: true
                            color: card.gh.trend === "bajando" ? Theme.crit
                                   : (card.gh.trend === "subiendo" ? Theme.ok : Theme.textSecondary)
                        }
                    }
                }
            }

            // Barra de rango térmico respecto a consignas (0..40 °C)
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: "Calef. " + card.gh.setpoints.minHeat + " °C"
                        font.family: Theme.monoFamily
                        font.pixelSize: 10
                        font.bold: true
                        color: Theme.textMuted
                    }
                    Item { Layout.fillWidth: true }
                    Text {
                        text: "Rango óptimo"
                        font.family: Theme.fontFamily
                        font.pixelSize: 10
                        font.bold: true
                        color: Theme.textMuted
                    }
                    Item { Layout.fillWidth: true }
                    Text {
                        text: "Vent. " + card.gh.setpoints.ventOpen + " °C"
                        font.family: Theme.monoFamily
                        font.pixelSize: 10
                        font.bold: true
                        color: Theme.textMuted
                    }
                }

                Rectangle {
                    id: rangeTrack
                    Layout.fillWidth: true
                    Layout.preferredHeight: 8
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
                        height: 12
                        y: -2
                        x: rangeTrack.width * rangeTrack.curFrac - 5
                        radius: 2
                        color: card.statusInfo.variant === "crit" ? Theme.crit
                               : (card.statusInfo.variant === "warn" ? Theme.warn : Theme.primary)
                        border.color: Theme.surface
                        border.width: 2
                    }
                }
            }

            // Cuadrícula 2x2 de métricas
            GridLayout {
                Layout.fillWidth: true
                columns: 2
                columnSpacing: 7
                rowSpacing: 7

                component MetricTile: Rectangle {
                    id: mTile
                    property string lbl: ""
                    property string val: ""
                    property color valColor: Theme.text
                    Layout.fillWidth: true
                    Layout.preferredHeight: 44
                    radius: Theme.radiusSm
                    color: Theme.surfaceSubtle
                    border.color: Theme.borderSubtle
                    border.width: 1

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 9
                        anchors.rightMargin: 9
                        anchors.topMargin: 5
                        anchors.bottomMargin: 5
                        spacing: 1
                        Text {
                            text: mTile.lbl
                            font.family: Theme.fontFamily
                            font.pixelSize: 10
                            font.bold: true
                            color: Theme.textMuted
                        }
                        Text {
                            text: mTile.val
                            font.family: Theme.monoFamily
                            font.pixelSize: 14
                            font.bold: true
                            color: mTile.valColor
                        }
                    }
                }

                MetricTile { lbl: "HUMEDAD AIRE"; val: card.gh.humidity + " %" }
                MetricTile { lbl: "ÚLTIMO RIEGO"; val: MockState.lastIrrigationOf(card.gh) }
                MetricTile { lbl: "SUELO NORTE"; val: card.gh.sectors[0].soilHumidity + " %" }
                MetricTile {
                    lbl: "SUELO SUR"
                    val: card.gh.sectors[1].soilHumidity + " %"
                    valColor: card.gh.sectors[1].soilHumidity < 56 ? Theme.warn : Theme.text
                }
            }

            // Mini sparkline 24h de humedad de suelo (Norte vs Sur)
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 32
                radius: Theme.radiusSm
                color: Theme.surfaceSubtle
                border.color: Theme.borderSubtle
                border.width: 1

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 9
                    anchors.rightMargin: 9
                    spacing: 8

                    Text {
                        text: "Suelo 24 h (N / S)"
                        font.family: Theme.fontFamily
                        font.pixelSize: 10
                        font.bold: true
                        color: Theme.textMuted
                    }

                    Item { Layout.fillWidth: true }

                    SparklineCanvas {
                        Layout.preferredWidth: 150
                        Layout.preferredHeight: 24
                        ghId: card.gh.id
                    }
                }
            }

            // Resumen de actuadores (2x2 chips)
            GridLayout {
                Layout.fillWidth: true
                columns: 2
                columnSpacing: 6
                rowSpacing: 5

                Repeater {
                    model: ["calefaccion", "ventanas", "mallas", "bomba"]

                    delegate: Rectangle {
                        id: chip
                        required property string modelData
                        readonly property var act: card.gh.actuators[chip.modelData]
                        readonly property bool isFault: chip.modelData === "bomba" && card.gh.pumpFault
                        readonly property bool isManual: act.mode === "manual"
                        readonly property bool isOn: act.on

                        Layout.fillWidth: true
                        Layout.preferredHeight: 26
                        radius: 2
                        color: chip.isFault ? Theme.critBg
                               : (chip.isManual ? Theme.manualBg
                                  : (chip.isOn ? Theme.activeEqSoft : Theme.surfaceSubtle))
                        border.color: chip.isFault ? Theme.critBorder
                                      : (chip.isManual ? Theme.manualBorder
                                         : (chip.isOn ? Theme.activeEqBorder : Theme.borderSubtle))
                        border.width: 1

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 7
                            anchors.rightMargin: 7
                            spacing: 4

                            Text {
                                text: chip.act.shortName
                                font.family: Theme.fontFamily
                                font.pixelSize: 11
                                font.bold: true
                                color: chip.isFault ? Theme.crit
                                       : (chip.isManual ? Theme.manual
                                          : (chip.isOn ? Theme.activeEq : Theme.textSecondary))
                            }

                            Item { Layout.fillWidth: true }

                            Text {
                                text: (chip.isFault ? "Averiada" : (chip.isOn ? chip.act.onText : chip.act.offText))
                                      + (chip.isManual ? " · M" : "")
                                font.family: Theme.fontFamily
                                font.pixelSize: 11
                                font.bold: chip.isFault || chip.isManual || chip.isOn
                                color: chip.isFault ? Theme.crit
                                       : (chip.isManual ? Theme.manual
                                          : (chip.isOn ? Theme.activeEq : Theme.textSecondary))
                                elide: Text.ElideRight
                            }
                        }
                    }
                }
            }
        }

        // Pie de acciones rápidas
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 48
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
                    contentItem: Text {
                        text: "Control"
                        font.family: Theme.fontFamily
                        font.pixelSize: 12
                        font.bold: true
                        color: "#ffffff"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }

                Button {
                    id: trBtn
                    Layout.fillWidth: true
                    Layout.preferredHeight: 32
                    onClicked: MockState.navigate("c04", card.gh.id)

                    background: Rectangle {
                        radius: Theme.radiusSm
                        color: trBtn.down ? Theme.surfaceRecessed : Theme.surface
                        border.color: Theme.borderStrong
                        border.width: 1
                    }
                    contentItem: Text {
                        text: "Tendencias"
                        font.family: Theme.fontFamily
                        font.pixelSize: 12
                        font.bold: true
                        color: Theme.text
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }

                Button {
                    id: progBtn
                    Layout.fillWidth: true
                    Layout.preferredHeight: 32
                    onClicked: MockState.navigate("c05", card.gh.id)

                    background: Rectangle {
                        radius: Theme.radiusSm
                        color: progBtn.down ? Theme.surfaceRecessed : Theme.surface
                        border.color: Theme.borderStrong
                        border.width: 1
                    }
                    contentItem: Text {
                        text: "Programar"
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
