import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../theme"
import "../state"

// C-00: Consola superior anodizada con distribución fija en 3 zonas (las pestañas nunca se desplazan)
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
            Layout.preferredWidth: 30
            Layout.preferredHeight: 30
            radius: 3
            color: Theme.primary
            border.color: "#3c7c61"
            border.width: 1

            Canvas {
                anchors.centerIn: parent
                width: 18
                height: 18
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = "#e8f5ee"
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(2, 15); ctx.lineTo(16, 15)
                    ctx.moveTo(3.5, 15); ctx.lineTo(3.5, 7); ctx.lineTo(9, 3); ctx.lineTo(14.5, 7); ctx.lineTo(14.5, 15)
                    ctx.moveTo(6.5, 15); ctx.lineTo(6.5, 10.5); ctx.lineTo(11.5, 10.5); ctx.lineTo(11.5, 15)
                    ctx.stroke()
                }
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

        Rectangle {
            visible: !MockState.isCaseta
            color: Theme.consoleSurface
            border.color: Theme.consoleBorder
            border.width: 1
            radius: 2
            implicitHeight: 20
            implicitWidth: platLbl.implicitWidth + 12

            Text {
                id: platLbl
                anchors.centerIn: parent
                text: "OFICINA 1920x1080"
                font.family: Theme.monoFamily
                font.pixelSize: 10
                font.bold: true
                color: Theme.consoleMuted
            }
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
            property int badgeCount: 0
            property bool badgeWarn: false
            readonly property bool isSelected: MockState.currentView === viewKey
                                               || (viewKey === "c01" && MockState.currentView === "c02")

            implicitHeight: MockState.isCaseta ? 48 : 42
            leftPadding: 15
            rightPadding: 15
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

            contentItem: Row {
                spacing: 7
                anchors.centerIn: parent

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

        NavTabButton {
            viewKey: "c01"
            labelText: MockState.isCaseta ? "Invernaderos" : "Supervisión"
        }

        NavTabButton {
            viewKey: "c03"
            labelText: "Alarmas"
            badgeCount: MockState.activeAlarms.length
            badgeWarn: MockState.activeAlarms.length > 0 && MockState.activeAlarms[0].severity !== "crit"
        }

        NavTabButton {
            visible: !MockState.isCaseta
            viewKey: "c04"
            labelText: "Tendencias"
        }

        NavTabButton {
            viewKey: "c05"
            labelText: MockState.isCaseta ? "Riego" : "Programación"
        }
    }

    // Zona derecha: Indicador Manual persistente (RF-15) + Pantalla LCD exterior
    RowLayout {
        anchors.right: parent.right
        anchors.rightMargin: 14
        anchors.verticalCenter: parent.verticalCenter
        spacing: 10

        Button {
            id: manualBtn
            visible: MockState.manualActuatorCount > 0
            implicitHeight: MockState.isCaseta ? 46 : 38
            leftPadding: 11
            rightPadding: 11
            onClicked: MockState.navigate(MockState.isCaseta ? "c01" : "c02", MockState.firstManualGhId)

            background: Rectangle {
                radius: 3
                color: manualBtn.down ? "#9c3d0e" : Theme.manual
                border.color: "#e68857"
                border.width: 2
            }
            contentItem: Text {
                text: MockState.manualActuatorCount === 1
                      ? ("MANUAL: INV-0" + MockState.firstManualGhId)
                      : (MockState.manualActuatorCount + " EN MANUAL")
                font.family: Theme.fontFamily
                font.pixelSize: 12
                font.bold: true
                color: "#ffffff"
                verticalAlignment: Text.AlignVCenter
            }
        }

        Rectangle {
            color: "#141714"
            border.color: "#353b34"
            border.width: 1
            radius: 3
            implicitHeight: 40
            implicitWidth: extCol.implicitWidth + 20

            Column {
                id: extCol
                anchors.centerIn: parent
                spacing: 1

                Text {
                    anchors.right: parent.right
                    text: MockState.isCaseta
                          ? ("Exterior " + MockState.exteriorTemp.toFixed(1) + " °C")
                          : ("Ext: " + MockState.exteriorTemp.toFixed(1) + " °C · " + MockState.exteriorHumidity + "% HR")
                    font.family: Theme.monoFamily
                    font.pixelSize: 12
                    font.bold: true
                    color: Theme.consoleText
                }

                Text {
                    anchors.right: parent.right
                    text: MockState.isCaseta
                          ? MockState.clockText
                          : (MockState.clockText + " · " + MockState.exteriorRadiation + " W/m²")
                    font.family: Theme.monoFamily
                    font.pixelSize: 11
                    color: Theme.consoleMuted
                }
            }
        }
    }
}
