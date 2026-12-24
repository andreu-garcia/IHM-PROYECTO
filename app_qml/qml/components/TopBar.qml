import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../theme"
import "../state"

// C-00: Consola superior anodizada con distribución fija en 3 zonas e iconografía clara
Rectangle {
    id: topBar
    color: Theme.consoleBg
    implicitHeight: MockState.isCaseta ? 62 : 58

    // Línea inferior verde botánico
    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 2
        color: Theme.primary
    }

    // Zona izquierda: Marca
    RowLayout {
        anchors.left: parent.left
        anchors.leftMargin: 14
        anchors.verticalCenter: parent.verticalCenter
        spacing: 9

        Rectangle {
            Layout.preferredWidth: 32
            Layout.preferredHeight: 32
            radius: 3
            color: Theme.primary
            border.color: "#3c7c61"
            border.width: 1

            AppIcon {
                anchors.centerIn: parent
                name: "greenhouse"
                size: 20
                color: "#e8f5ee"
            }
        }

        Text {
            text: "AGROCONTROL"
            font.family: Theme.fontFamily
            font.pixelSize: 15
            font.bold: true
            font.letterSpacing: 0.8
            color: Theme.consoleText
        }
    }

    // Zona central fija (anclada al centro horizontal — no se mueve al aparecer avisos a la derecha)
    Row {
        anchors.centerIn: parent
        spacing: 6

        component NavTabButton: Button {
            id: tabBtn
            property string viewKey: ""
            property string labelText: ""
            property string iconName: ""
            property int badgeCount: 0
            property bool badgeWarn: false
            readonly property bool isSelected: MockState.currentView === viewKey
                                               || (viewKey === "c01" && MockState.currentView === "c02")

            implicitHeight: MockState.isCaseta ? 48 : 42
            leftPadding: 14
            rightPadding: 14
            hoverEnabled: true

            onClicked: MockState.navigate(viewKey)

            background: Rectangle {
                radius: 3
                color: tabBtn.isSelected ? Theme.surface
                                         : (tabBtn.hovered ? Theme.consoleSurface : "transparent")
                border.color: tabBtn.isSelected ? Theme.surface
                                                : (tabBtn.hovered ? Theme.consoleBorder : "transparent")
                border.width: 1

                Rectangle {
                    visible: tabBtn.isSelected
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    height: 3
                    color: Theme.primary
                }
            }

            contentItem: Item {
                implicitWidth: navInnerRow.implicitWidth
                implicitHeight: navInnerRow.implicitHeight

                Row {
                    id: navInnerRow
                    spacing: 7
                    anchors.centerIn: parent

                    AppIcon {
                        visible: tabBtn.iconName.length > 0
                        name: tabBtn.iconName
                        size: MockState.isCaseta ? 18 : 16
                        color: tabBtn.isSelected ? Theme.primary : (tabBtn.hovered ? "#ffffff" : "#b9b4a8")
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        text: tabBtn.labelText
                        font.family: Theme.fontFamily
                        font.pixelSize: MockState.isCaseta ? 14 : 13
                        font.bold: true
                        color: tabBtn.isSelected ? Theme.text : (tabBtn.hovered ? "#ffffff" : "#b9b4a8")
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Rectangle {
                        visible: tabBtn.badgeCount > 0
                        width: Math.max(20, cntTxt.implicitWidth + 8)
                        height: 19
                        radius: 2
                        color: tabBtn.badgeWarn ? Theme.warn : Theme.crit
                        anchors.verticalCenter: parent.verticalCenter

                        Text {
                            id: cntTxt
                            anchors.centerIn: parent
                            text: String(tabBtn.badgeCount)
                            font.family: Theme.monoFamily
                            font.pixelSize: 11
                            font.bold: true
                            color: "#ffffff"
                        }
                    }
                }
            }
        }

        NavTabButton {
            viewKey: "c01"
            iconName: "greenhouse"
            labelText: MockState.isCaseta ? "Invernaderos" : "Supervisión"
        }

        NavTabButton {
            viewKey: "c03"
            iconName: "bell"
            labelText: "Alarmas"
            badgeCount: MockState.activeAlarms.length
            badgeWarn: MockState.activeAlarms.length > 0 && MockState.activeAlarms[0].severity !== "crit"
        }

        NavTabButton {
            visible: !MockState.isCaseta
            viewKey: "c04"
            iconName: "chart"
            labelText: "Tendencias"
        }

        NavTabButton {
            viewKey: "c05"
            iconName: MockState.isCaseta ? "droplet" : "calendar"
            labelText: MockState.isCaseta ? "Riego" : "Programación"
        }
    }

    // Zona derecha: Indicador Manual persistente (RF-15) + LCD exterior icónico
    RowLayout {
        anchors.right: parent.right
        anchors.rightMargin: 14
        anchors.verticalCenter: parent.verticalCenter
        spacing: 10

        Button {
            id: manualBtn
            visible: MockState.manualActuatorCount > 0
            implicitHeight: MockState.isCaseta ? 46 : 38
            leftPadding: 10
            rightPadding: 10
            onClicked: {
                MockState.detailSubTab = "actuators"
                MockState.navigate("c02", MockState.firstManualGhId)
            }

            background: Rectangle {
                radius: 3
                color: manualBtn.down ? "#9c3d0e" : Theme.manual
                border.color: "#e68857"
                border.width: 2
            }
            contentItem: ButtonLabel {
                iconName: "hand"
                iconSize: 15
                text: MockState.manualActuatorCount === 1
                      ? ("INV-0" + MockState.firstManualGhId)
                      : (MockState.manualActuatorCount + " MANUAL")
                fontSize: 12
                color: "#ffffff"
            }
        }

        // LCD exterior compacto basado en iconos (elimina prefijos textuales "Exterior / Ext / HR")
        Rectangle {
            color: "#141714"
            border.color: "#353b34"
            border.width: 1
            radius: 3
            implicitHeight: 40
            implicitWidth: extRow.implicitWidth + 18

            RowLayout {
                id: extRow
                anchors.centerIn: parent
                spacing: MockState.isCaseta ? 10 : 12

                Row {
                    spacing: 4
                    AppIcon { name: "thermometer"; size: 14; color: Theme.consoleMuted; anchors.verticalCenter: parent.verticalCenter }
                    Text {
                        text: MockState.exteriorTemp.toFixed(1) + "°C"
                        font.family: Theme.monoFamily
                        font.pixelSize: 12
                        font.bold: true
                        color: Theme.consoleText
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                Row {
                    visible: !MockState.isCaseta
                    spacing: 4
                    AppIcon { name: "droplet"; size: 13; color: Theme.consoleMuted; anchors.verticalCenter: parent.verticalCenter }
                    Text {
                        text: MockState.exteriorHumidity + "%"
                        font.family: Theme.monoFamily
                        font.pixelSize: 12
                        color: Theme.consoleText
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                Row {
                    visible: !MockState.isCaseta
                    spacing: 4
                    AppIcon { name: "sun"; size: 14; color: Theme.consoleMuted; anchors.verticalCenter: parent.verticalCenter }
                    Text {
                        text: MockState.exteriorRadiation + " W/m²"
                        font.family: Theme.monoFamily
                        font.pixelSize: 11
                        color: Theme.consoleMuted
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                Row {
                    spacing: 4
                    AppIcon { name: "clock"; size: 13; color: Theme.consoleMuted; anchors.verticalCenter: parent.verticalCenter }
                    Text {
                        text: MockState.clockText
                        font.family: Theme.monoFamily
                        font.pixelSize: 12
                        font.bold: true
                        color: Theme.consoleMuted
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }
        }
    }
}
