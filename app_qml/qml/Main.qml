import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "theme"
import "state"
import "components"
import "alarms"
import "supervision"
import "trends"
import "programming"

ApplicationWindow {
    id: win
    visible: true
    title: "AgroControl — Supervisión de Invernaderos"
    color: "#181a17"

    width: MockState.isCaseta ? 1024 : 1366
    height: MockState.isCaseta ? 640 : 820
    minimumWidth: 1024
    minimumHeight: 640

    property var pendingConfirmCallback: null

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
        function onConfirmRequested(title, message, summary, confirmLabel, confirmTone, callback) {
            confirmDialog.dialogTitle = title
            confirmDialog.messageText = message
            confirmDialog.summaryText = summary
            confirmDialog.confirmLabel = confirmLabel
            confirmDialog.confirmColor = confirmTone === "crit" ? Theme.crit
                                       : (confirmTone === "warn" ? Theme.warn
                                          : (confirmTone === "ok" ? Theme.ok : Theme.primary))
            win.pendingConfirmCallback = callback
            confirmDialog.open()
        }
    }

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

        // Barra discreta de pruebas del prototipo navegable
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
                    text: "Pruebas:"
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
                    labelText: "Restablecer"
                    onClicked: MockState.resetDemo()
                }
            }
        }

        // Contenedor de la aplicación (1024x600 en Caseta, pantalla completa en Oficina)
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

                    TopBar {
                        Layout.fillWidth: true
                    }

                    AlarmBanner {
                        Layout.fillWidth: true
                    }

                    Item {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.margins: MockState.isCaseta ? 10 : 14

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
                            SupervisionView {}

                            // 1 — C-02: Detalle y control remoto
                            GreenhouseDetailView {}

                            // 2 — C-03: Alarmas e histórico auditable
                            AlarmsView {}

                            // 3 — C-04: Tendencias e históricos
                            TrendsView {}

                            // 4 — C-05: Riego y programación
                            IrrigationProgrammingView {}
                        }
                    }
                }

                // C-06: Modal reutilizable transversal
                ConfirmDialog {
                    id: confirmDialog
                    onConfirmed: {
                        if (win.pendingConfirmCallback) {
                            var fn = win.pendingConfirmCallback
                            win.pendingConfirmCallback = null
                            fn()
                        }
                    }
                    onRejected: win.pendingConfirmCallback = null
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
