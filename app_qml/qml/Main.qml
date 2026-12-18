import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "theme"
import "state"
import "components"
import "alarms"

ApplicationWindow {
    id: win
    visible: true
    title: "AgroControl — Supervisión de Invernaderos"
    color: "#181a17"

    // En Caseta reservamos 40px para la barra discreta de pruebas del prototipo,
    // dejando exactamente 1024x600 para la interfaz de campo.
    width: MockState.isCaseta ? 1024 : 1366
    height: MockState.isCaseta ? 640 : 820
    minimumWidth: 1024
    minimumHeight: 640

    // Ajusta el tamaño de ventana al alternar entre Caseta y Oficina
    Connections {
        target: MockState
        function onPlatformChanged() {
            if (MockState.isCaseta) {
                win.width = 1024
                win.height = 640
            } else {
                win.width = Math.max(win.width, 1366)
                win.height = Math.max(win.height, 820)
            }
        }
        function onToastRequested(message) {
            toastText.text = message
            toastBanner.visible = true
            toastTimer.restart()
        }
    }

    // Botón compacto reutilizable para la barra superior de demostración del prototipo
    component DemoPill: Button {
        id: pill
        property string labelText: ""
        property bool activeState: false
        property color activeBg: Theme.primary

        implicitHeight: 26
        leftPadding: 9
        rightPadding: 9

        background: Rectangle {
            radius: 3
            color: pill.activeState ? pill.activeBg : (pill.hovered ? "#2a2f2a" : "#1d211d")
            border.color: pill.activeState ? Qt.lighter(pill.activeBg, 1.3) : "#383e38"
            border.width: 1
        }

        contentItem: Text {
            text: pill.labelText
            font.family: Theme.fontFamily
            font.pixelSize: 12
            font.bold: true
            color: pill.activeState ? "#ffffff" : "#d0cbc0"
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignHCenter
        }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // Barra discreta de pruebas del prototipo navegable (Entrega 4)
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 40
            color: Theme.simBarBg

            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: 1
                color: "#2c312c"
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 6

                Text {
                    text: "PROTOTIPO"
                    font.family: Theme.monoFamily
                    font.pixelSize: 11
                    font.bold: true
                    color: Theme.consoleMuted
                }

                DemoPill {
                    labelText: "Caseta (1024x600)"
                    activeState: MockState.isCaseta
                    activeBg: Theme.primary
                    onClicked: MockState.setPlatform("caseta")
                }

                DemoPill {
                    labelText: "Oficina (1920x1080)"
                    activeState: !MockState.isCaseta
                    activeBg: Theme.primary
                    onClicked: MockState.setPlatform("oficina")
                }

                Rectangle {
                    Layout.preferredWidth: 1
                    Layout.preferredHeight: 18
                    color: "#333933"
                }

                Item { Layout.fillWidth: true }

                Text {
                    visible: win.width >= 1100
                    text: "Pruebas de alarma:"
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                    color: Theme.consoleMuted
                }

                DemoPill {
                    labelText: "Pre-alerta"
                    activeState: MockState.faultPreAlerta
                    activeBg: Theme.warn
                    onClicked: MockState.toggleDemoFault("prealerta")
                }

                DemoPill {
                    labelText: "Helada"
                    activeState: MockState.faultHelada
                    activeBg: Theme.crit
                    onClicked: MockState.toggleDemoFault("helada")
                }

                DemoPill {
                    labelText: "Bomba"
                    activeState: MockState.faultBomba
                    activeBg: Theme.crit
                    onClicked: MockState.toggleDemoFault("bomba")
                }

                DemoPill {
                    labelText: "Corte agua"
                    activeState: MockState.faultCorteAgua
                    activeBg: Theme.crit
                    onClicked: MockState.toggleDemoFault("corteAgua")
                }

                DemoPill {
                    labelText: "Sensor"
                    activeState: MockState.faultSensorSinDatos
                    activeBg: Theme.sensor
                    onClicked: MockState.toggleDemoFault("sensor")
                }

                DemoPill {
                    labelText: "Manual"
                    activeState: MockState.manualActuatorCount > 0
                    activeBg: Theme.manual
                    onClicked: {
                        MockState.manualActuatorCount = MockState.manualActuatorCount > 0 ? 0 : 1
                        MockState.firstManualGhId = 3
                    }
                }

                DemoPill {
                    labelText: "Restablecer"
                    onClicked: MockState.resetDemo()
                }
            }
        }

        // Contenedor de la aplicación (centrado 1024x600 en Caseta, pantalla completa en Oficina)
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            Rectangle {
                id: appViewport
                color: Theme.bg
                clip: true

                width: MockState.isCaseta ? Math.min(parent.width, 1024) : parent.width
                height: MockState.isCaseta ? Math.min(parent.height, 600) : parent.height
                anchors.centerIn: parent

                ColumnLayout {
                    anchors.fill: parent
                    spacing: 0

                    // C-00: Barra superior persistente
                    TopBar {
                        Layout.fillWidth: true
                    }

                    // C-00: Banner persistente de alarma prioritaria
                    AlarmBanner {
                        Layout.fillWidth: true
                    }

                    // Área principal de vistas
                    Item {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.margins: MockState.isCaseta ? 12 : 16

                        StackLayout {
                            anchors.fill: parent
                            currentIndex: {
                                if (MockState.currentView === "c01") return 0
                                if (MockState.currentView === "c02") return 1
                                if (MockState.currentView === "c03") return 2
                                if (MockState.currentView === "c04") return 3
                                if (MockState.currentView === "c05") return 4
                                return 0
                            }

                            // 0 — C-01: Supervisión general
                            Item {}

                            // 1 — C-02: Detalle de invernadero
                            Item {}

                            // 2 — C-03: Alarmas e histórico auditable
                            AlarmsView {}

                            // 3 — C-04: Tendencias e históricos
                            Item {}

                            // 4 — C-05: Riego y programación
                            Item {}
                        }
                    }
                }

                // C-06: Modal reutilizable transversal
                ConfirmDialog {
                    id: confirmDialog
                }

                // Aviso temporal no intrusivo (Toast)
                Rectangle {
                    id: toastBanner
                    visible: false
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.rightMargin: 16
                    anchors.bottomMargin: 16
                    z: 20
                    color: Theme.consoleBg
                    border.color: Theme.primary
                    border.width: 2
                    radius: Theme.radius
                    implicitHeight: 38
                    implicitWidth: Math.min(toastText.implicitWidth + 28, appViewport.width - 32)

                    Text {
                        id: toastText
                        anchors.centerIn: parent
                        font.family: Theme.fontFamily
                        font.pixelSize: 13
                        font.bold: true
                        color: Theme.consoleText
                        elide: Text.ElideRight
                        width: parent.width - 20
                        horizontalAlignment: Text.AlignHCenter
                    }

                    Timer {
                        id: toastTimer
                        interval: 3200
                        onTriggered: toastBanner.visible = false
                    }
                }
            }
        }
    }
}
