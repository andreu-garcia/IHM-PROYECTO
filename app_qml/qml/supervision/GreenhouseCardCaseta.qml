pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../theme"
import "../state"
import "../components"

// Tarjeta de invernadero para Caseta táctil (1024x600):
// Datos principales siempre visibles + bloque de clima integrado (Automático / Manual) sin scroll.
Rectangle {
    id: card
    required property var gh

    readonly property var statusInfo: MockState.getGhStatus(card.gh)
    readonly property bool climateManual: MockState.isClimateManual(card.gh)
    readonly property bool hasAlarmBanner: MockState.activeAlarms.length > 0
    readonly property bool isFocused: MockState.focusGhId === card.gh.id

    readonly property color spineColor: {
        if (statusInfo.variant === "crit") return Theme.crit
        if (statusInfo.variant === "sensor") return Theme.sensor
        if (statusInfo.variant === "warn") return Theme.warn
        return Theme.ok
    }

    color: Theme.surface
    border.color: isFocused ? Theme.primary : (statusInfo.variant === "crit" ? Theme.critBorder : Theme.border)
    border.width: isFocused ? 2 : 1
    radius: Theme.radius
    clip: true

    // Banda superior de estado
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

        // Cabecera: código, nombre, cultivo y badge de estado
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: card.hasAlarmBanner ? 48 : 54
            color: Theme.surfaceSubtle

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 10
                spacing: 6

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 1

                    RowLayout {
                        spacing: 6
                        Rectangle {
                            color: Theme.text
                            radius: 2
                            implicitHeight: 17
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

        // Cuerpo de la tarjeta
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.margins: card.hasAlarmBanner ? 8 : 10
            spacing: card.hasAlarmBanner ? 6 : 8

            // Bloque Temperatura + Humedad lateral integrada
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: card.hasAlarmBanner ? 64 : 74
                radius: Theme.radiusSm
                color: card.gh.tempValid ? Theme.surfaceSubtle : Theme.sensorBg
                border.color: card.gh.tempValid ? Theme.borderSubtle : Theme.sensorBorder
                border.width: 1

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    spacing: 8

                    // Izquierda: Temperatura o Sensor sin datos
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2

                        Text {
                            text: card.gh.tempValid ? "TEMPERATURA" : "SENSOR SIN DATOS"
                            font.family: Theme.fontFamily
                            font.pixelSize: 10
                            font.bold: true
                            font.letterSpacing: 0.5
                            color: card.gh.tempValid ? Theme.textMuted : Theme.sensor
                        }

                        RowLayout {
                            visible: card.gh.tempValid
                            spacing: 6

                            Text {
                                text: card.gh.temp.toFixed(1) + " °C"
                                font.family: Theme.monoFamily
                                font.pixelSize: card.hasAlarmBanner ? 24 : 26
                                font.bold: true
                                color: card.statusInfo.variant === "crit" ? Theme.crit
                                       : (card.statusInfo.variant === "warn" ? Theme.warn : Theme.text)
                            }

                            Rectangle {
                                radius: 2
                                implicitHeight: 20
                                implicitWidth: trTxt.implicitWidth + 10
                                color: card.gh.trend === "bajando" ? Theme.critBg
                                       : (card.gh.trend === "subiendo" ? Theme.okBg : Theme.surface)
                                border.color: card.gh.trend === "bajando" ? Theme.critBorder
                                              : (card.gh.trend === "subiendo" ? Theme.okBorder : Theme.border)
                                border.width: 1

                                Text {
                                    id: trTxt
                                    anchors.centerIn: parent
                                    text: card.gh.trend === "bajando" ? "Bajando"
                                          : (card.gh.trend === "subiendo" ? "Subiendo" : "Estable")
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 11
                                    font.bold: true
                                    color: card.gh.trend === "bajando" ? Theme.crit
                                           : (card.gh.trend === "subiendo" ? Theme.ok : Theme.textSecondary)
                                }
                            }
                        }

                        Text {
                            visible: !card.gh.tempValid
                            text: "Última: " + card.gh.lastValidTemp.toFixed(1) + " °C (" + card.gh.lastValidTime + ")"
                            font.family: Theme.monoFamily
                            font.pixelSize: 12
                            font.bold: true
                            color: Theme.sensor
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                    }

                    // Separador vertical
                    Rectangle {
                        Layout.preferredWidth: 1
                        Layout.fillHeight: true
                        Layout.topMargin: 8
                        Layout.bottomMargin: 8
                        color: card.gh.tempValid ? Theme.border : Theme.sensorBorder
                    }

                    // Derecha: Humedad compacta
                    ColumnLayout {
                        Layout.preferredWidth: 66
                        spacing: 1

                        Text {
                            Layout.alignment: Qt.AlignRight
                            text: "HUMEDAD"
                            font.family: Theme.fontFamily
                            font.pixelSize: 10
                            font.bold: true
                            color: Theme.textMuted
                        }

                        Text {
                            Layout.alignment: Qt.AlignRight
                            text: card.gh.humidity + " %"
                            font.family: Theme.monoFamily
                            font.pixelSize: 18
                            font.bold: true
                            color: Theme.text
                        }
                    }
                }
            }

            // Franja fija de datos: Último riego + Humedad suelo N/S (siempre visible)
            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: card.hasAlarmBanner ? 40 : 44
                    radius: Theme.radiusSm
                    color: Theme.surfaceSubtle
                    border.color: Theme.borderSubtle
                    border.width: 1

                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 1
                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: "ÚLT. RIEGO"
                            font.family: Theme.fontFamily
                            font.pixelSize: 10
                            font.bold: true
                            color: Theme.textMuted
                        }
                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: MockState.lastIrrigationOf(card.gh)
                            font.family: Theme.monoFamily
                            font.pixelSize: 13
                            font.bold: true
                            color: Theme.text
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: card.hasAlarmBanner ? 40 : 44
                    radius: Theme.radiusSm
                    color: Theme.surfaceSubtle
                    border.color: Theme.borderSubtle
                    border.width: 1

                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 1
                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: "SUELO"
                            font.family: Theme.fontFamily
                            font.pixelSize: 10
                            font.bold: true
                            color: Theme.textMuted
                        }
                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: "N " + card.gh.sectors[0].soilHumidity + "% · S " + card.gh.sectors[1].soilHumidity + "%"
                            font.family: Theme.monoFamily
                            font.pixelSize: 12
                            font.bold: true
                            color: card.gh.sectors[1].soilHumidity < 56 ? Theme.warn : Theme.text
                        }
                    }
                }
            }

            // Bloque integrado de Clima (Automático / Manual) — misma altura en ambos modos
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: Theme.radiusSm
                color: card.climateManual ? Theme.manualBg : Theme.surfaceSubtle
                border.color: card.climateManual ? Theme.manualBorder : Theme.border
                border.width: 1

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: card.hasAlarmBanner ? 7 : 8
                    spacing: card.hasAlarmBanner ? 5 : 6

                    // Cabecera de Clima + Interruptor Manual
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6

                        Text {
                            text: card.climateManual ? "CLIMA · MANUAL" : "CLIMA · AUTOMÁTICO"
                            font.family: Theme.fontFamily
                            font.pixelSize: 11
                            font.bold: true
                            font.letterSpacing: 0.4
                            color: card.climateManual ? Theme.manual : Theme.textSecondary
                            Layout.fillWidth: true
                            elide: Text.ElideRight
                        }

                        ManualSwitch {
                            checked: card.climateManual
                            onToggled: MockState.setClimateMode(card.gh.id, card.climateManual ? "auto" : "manual")
                        }
                    }

                    // 3 filas de actuadores climáticos (misma altura en Automático y Manual)
                    Repeater {
                        model: [
                            { key: "calefaccion", title: "Calefacción" },
                            { key: "ventanas",    title: "Ventanas" },
                            { key: "mallas",      title: "Mallas" }
                        ]

                        delegate: Rectangle {
                            id: actRow
                            required property var modelData
                            readonly property var act: card.gh.actuators[actRow.modelData.key]
                            readonly property bool isOn: act.on

                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            Layout.minimumHeight: 34
                            radius: Theme.radiusSm
                            color: Theme.surface
                            border.color: actRow.isOn ? Theme.activeEqBorder : Theme.borderSubtle
                            border.width: 1

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 9
                                anchors.rightMargin: 7
                                spacing: 6

                                Text {
                                    text: actRow.modelData.title
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 13
                                    font.bold: true
                                    color: Theme.text
                                    Layout.fillWidth: true
                                }

                                // En Automático: indicador de lectura fija
                                RowLayout {
                                    visible: !card.climateManual
                                    spacing: 6

                                    Rectangle {
                                        Layout.preferredWidth: 8
                                        Layout.preferredHeight: 8
                                        radius: 1
                                        color: actRow.isOn ? Theme.activeEq : Theme.borderStrong
                                    }

                                    Text {
                                        text: actRow.isOn ? actRow.act.onText : actRow.act.offText
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 12
                                        font.bold: true
                                        color: actRow.isOn ? Theme.activeEq : Theme.textSecondary
                                    }
                                }

                                // En Manual: botón pulsador de una sola línea con LED integrado
                                Button {
                                    id: manBtn
                                    visible: card.climateManual
                                    Layout.preferredHeight: 30
                                    Layout.preferredWidth: 112
                                    padding: 0
                                    onClicked: MockState.requestActuatorToggle(card.gh.id, actRow.modelData.key)

                                    background: Rectangle {
                                        radius: Theme.radiusSm
                                        color: actRow.isOn
                                               ? (manBtn.down ? Theme.activeEqHover : Theme.activeEq)
                                               : (manBtn.down ? Theme.surfaceRecessed : Theme.surfaceSubtle)
                                        border.color: actRow.isOn ? Theme.activeEqHover : Theme.borderStrong
                                        border.width: 1
                                    }

                                    contentItem: Row {
                                        anchors.centerIn: parent
                                        spacing: 6

                                        Rectangle {
                                            width: 7
                                            height: 7
                                            radius: 1
                                            anchors.verticalCenter: parent.verticalCenter
                                            color: actRow.isOn ? "#ffffff" : Theme.textMuted
                                        }

                                        Text {
                                            text: actRow.isOn ? actRow.act.onText : actRow.act.offText
                                            font.family: Theme.fontFamily
                                            font.pixelSize: 12
                                            font.bold: true
                                            color: actRow.isOn ? "#ffffff" : Theme.text
                                            anchors.verticalCenter: parent.verticalCenter
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // Botón de alerta de riego directo a C-05 si hay avería o corte de agua
                    Button {
                        id: irrAlertBtn
                        visible: card.gh.pumpFault || card.gh.waterCut
                        Layout.fillWidth: true
                        Layout.preferredHeight: 30
                        onClicked: MockState.navigate("c05", card.gh.id)

                        background: Rectangle {
                            radius: Theme.radiusSm
                            color: irrAlertBtn.down ? "#85151a" : Theme.crit
                        }

                        contentItem: Text {
                            text: card.gh.pumpFault ? "Bomba averiada · Ir a Riego" : "Corte de agua · Ir a Riego"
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
    }
}
