pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../theme"
import "../state"
import "../components"

// Nivel 1 (Resumen) para Caseta táctil (1024x600):
// Tarjeta limpia con SOLO información mínima esencial. Al pulsar abre el detalle individual de este invernadero.
Rectangle {
    id: card
    required property var gh

    readonly property var statusInfo: MockState.getGhStatus(card.gh)
    readonly property bool anyManual: MockState.isAnyManual(card.gh)
    readonly property bool hasIrrFault: card.gh.pumpFault || card.gh.waterCut
    readonly property bool hasAlarmBanner: MockState.activeAlarms.length > 0
    readonly property bool isFocused: MockState.focusGhId === card.gh.id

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

    color: cardArea.pressed ? Theme.surfaceSubtle : Theme.surface
    border.color: isFocused ? Theme.primary : (statusInfo.variant === "crit" ? Theme.critBorder : Theme.border)
    border.width: (isFocused || statusInfo.variant === "crit") ? 2 : 1
    radius: Theme.radius
    clip: true

    // Banda superior de estado (Figura-Fondo)
    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        height: 5
        color: card.spineColor
    }

    // Toda la tarjeta es pulsable para reducir errores táctiles (RNF-01)
    MouseArea {
        id: cardArea
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: MockState.navigate("c02", card.gh.id)
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.topMargin: 5
        spacing: 0

        // Cabecera limpia: identidad + cultivo + estado
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: card.hasAlarmBanner ? 52 : 58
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
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                    }

                    Text {
                        text: card.gh.crop
                        font.family: Theme.fontFamily
                        font.pixelSize: 12
                        color: Theme.textMuted
                    }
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

        // Cuerpo minimalista (solo lo esencial)
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.margins: card.hasAlarmBanner ? 10 : 14
            spacing: card.hasAlarmBanner ? 8 : 12

            // Bloque central protagonista: Temperatura + tendencia + rango térmico visual
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: card.hasAlarmBanner ? 96 : 124
                radius: Theme.radiusSm
                color: card.gh.tempValid ? Theme.surfaceSubtle : Theme.sensorBg
                border.color: card.gh.tempValid ? Theme.borderSubtle : Theme.sensorBorder
                border.width: 1

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 8

                    Item { Layout.fillHeight: true }

                    RowLayout {
                        visible: card.gh.tempValid
                        Layout.alignment: Qt.AlignHCenter
                        spacing: 8

                        AppIcon {
                            name: "thermometer"
                            size: 26
                            color: card.statusInfo.variant === "crit" ? Theme.crit
                                   : (card.statusInfo.variant === "warn" ? Theme.warn : Theme.primary)
                        }

                        Text {
                            text: card.gh.temp.toFixed(1) + " °C"
                            font.family: Theme.monoFamily
                            font.pixelSize: card.hasAlarmBanner ? 30 : 34
                            font.bold: true
                            color: card.statusInfo.variant === "crit" ? Theme.crit
                                   : (card.statusInfo.variant === "warn" ? Theme.warn : Theme.text)
                        }

                        AppIcon {
                            name: card.trendIcon(card.gh.trend)
                            size: 22
                            color: card.trendColor(card.gh.trend)
                            strokeWidth: 2.2
                        }
                    }

                    RowLayout {
                        visible: !card.gh.tempValid
                        Layout.alignment: Qt.AlignHCenter
                        spacing: 6

                        AppIcon { name: "sensor-off"; size: 22; color: Theme.sensor }
                        Text {
                            text: "Sin lectura"
                            font.family: Theme.fontFamily
                            font.pixelSize: 18
                            font.bold: true
                            color: Theme.sensor
                        }
                    }

                    Text {
                        visible: !card.gh.tempValid
                        Layout.alignment: Qt.AlignHCenter
                        text: "Últ.: " + card.gh.lastValidTemp.toFixed(1) + " °C (" + card.gh.lastValidTime + ")"
                        font.family: Theme.monoFamily
                        font.pixelSize: 12
                        font.bold: true
                        color: Theme.sensor
                    }

                    // Barra visual limpia de rango óptimo (0..40 °C, sin texto redundante)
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
                            id: casRangeTrack
                            Layout.fillWidth: true
                            Layout.preferredHeight: 7
                            radius: 2
                            color: "#dcd6c9"

                            readonly property real minF: Math.max(0, Math.min(1, card.gh.setpoints.minHeat / 40.0))
                            readonly property real maxF: Math.max(0, Math.min(1, card.gh.setpoints.ventOpen / 40.0))
                            readonly property real curF: Math.max(0.02, Math.min(0.98, (card.gh.tempValid ? card.gh.temp : card.gh.lastValidTemp) / 40.0))

                            Rectangle {
                                x: casRangeTrack.width * casRangeTrack.minF
                                width: Math.max(8, casRangeTrack.width * (casRangeTrack.maxF - casRangeTrack.minF))
                                height: parent.height
                                color: "#a9ccb5"
                            }

                            Rectangle {
                                visible: card.gh.tempValid
                                width: 10
                                height: 11
                                y: -2
                                x: casRangeTrack.width * casRangeTrack.curF - 5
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

                    Item { Layout.fillHeight: true }
                }
            }

            // Franja única de 3 datos esenciales con iconos (sin etiquetas redundantes)
            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 46
                    radius: Theme.radiusSm
                    color: Theme.surfaceSubtle
                    border.color: Theme.borderSubtle
                    border.width: 1

                    Row {
                        anchors.centerIn: parent
                        spacing: 5
                        AppIcon { name: "droplet"; size: 15; color: Theme.activeEq; anchors.verticalCenter: parent.verticalCenter }
                        Text {
                            text: card.gh.humidity + "%"
                            font.family: Theme.monoFamily
                            font.pixelSize: 14
                            font.bold: true
                            color: Theme.text
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 46
                    radius: Theme.radiusSm
                    color: Theme.surfaceSubtle
                    border.color: Theme.borderSubtle
                    border.width: 1

                    Row {
                        anchors.centerIn: parent
                        spacing: 5
                        AppIcon { name: "soil"; size: 15; color: Theme.primary; anchors.verticalCenter: parent.verticalCenter }
                        Text {
                            text: card.gh.sectors[0].soilHumidity + "/" + card.gh.sectors[1].soilHumidity + "%"
                            font.family: Theme.monoFamily
                            font.pixelSize: 13
                            font.bold: true
                            color: card.gh.sectors[1].soilHumidity < 56 ? Theme.warn : Theme.text
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 46
                    radius: Theme.radiusSm
                    color: Theme.surfaceSubtle
                    border.color: Theme.borderSubtle
                    border.width: 1

                    Row {
                        anchors.centerIn: parent
                        spacing: 5
                        AppIcon { name: "clock"; size: 14; color: Theme.textMuted; anchors.verticalCenter: parent.verticalCenter }
                        Text {
                            text: MockState.lastIrrigationOf(card.gh)
                            font.family: Theme.monoFamily
                            font.pixelSize: 13
                            font.bold: true
                            color: Theme.text
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }
            }

            // Indicadores por excepción (solo aparecen si hay modo Manual o fallo de riego)
            RowLayout {
                visible: card.anyManual || card.hasIrrFault
                Layout.fillWidth: true
                spacing: 6

                StatusBadge {
                    visible: card.anyManual
                    text: "Manual"
                    variant: "manual"
                }

                StatusBadge {
                    visible: card.hasIrrFault
                    text: card.gh.pumpFault ? "Bomba" : "Sin agua"
                    variant: "crit"
                }

                Item { Layout.fillWidth: true }
            }

            Item { Layout.fillHeight: true }

            // Botón táctil grande de entrada al detalle individual (>= 48px, RNF-01)
            Button {
                id: openBtn
                Layout.fillWidth: true
                Layout.preferredHeight: Theme.touchMin
                onClicked: MockState.navigate("c02", card.gh.id)

                background: Rectangle {
                    radius: Theme.radiusSm
                    color: openBtn.down ? Theme.primaryHover
                                        : (card.statusInfo.variant === "crit" ? Theme.crit : Theme.primary)
                }

                contentItem: ButtonLabel {
                    iconName: "sliders"
                    trailingIconName: "arrow-right"
                    text: "Abrir control"
                    fontSize: 14
                    iconSize: 16
                    spacing: 8
                    color: "#ffffff"
                }
            }
        }
    }
}
