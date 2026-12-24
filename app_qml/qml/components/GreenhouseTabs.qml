pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../theme"
import "../state"

// Selector unificado de pestañas de carpeta por invernadero (Consistencia interna + Gestalt Semejanza y Región Común).
// Reutilizado en Supervisión/Invernaderos (con pestaña Resumen opcional), Tendencias y Riego/Programación.
RowLayout {
    id: ghTabs
    // 0 = Resumen (cuando showOverviewTab es true), 1..3 = Invernadero 1..3
    property int selectedId: 1
    property bool showOverviewTab: false
    property string overviewLabel: "Resumen"
    // "climate" muestra estado global; "irrigation" marca averías de bomba/agua
    property string statusMode: "climate"

    signal tabSelected(int tabId)

    readonly property bool hasAlarmBanner: MockState.activeAlarms.length > 0
    readonly property int tabHeight: MockState.isCaseta ? (hasAlarmBanner ? 44 : 48) : 44

    Layout.fillWidth: true
    Layout.fillHeight: false
    Layout.preferredHeight: tabHeight
    Layout.minimumHeight: tabHeight
    Layout.maximumHeight: tabHeight
    spacing: 4
    z: 2

    function statusIconFor(variant) {
        if (variant === "crit") return "alert"
        if (variant === "sensor") return "sensor-off"
        if (variant === "warn") return "warn"
        return "check"
    }

    function statusColorFor(variant) {
        if (variant === "crit") return Theme.crit
        if (variant === "sensor") return Theme.sensor
        if (variant === "warn") return Theme.warn
        return Theme.ok
    }

    // Pestaña opcional "Resumen" (nivel 1: selección modular de invernadero)
    Button {
        id: ovTab
        visible: ghTabs.showOverviewTab
        readonly property bool isAct: ghTabs.selectedId === 0
        readonly property bool hasAnyAlarm: MockState.activeAlarms.length > 0

        Layout.preferredWidth: MockState.isCaseta ? 156 : 184
        Layout.fillHeight: true
        hoverEnabled: true
        onClicked: ghTabs.tabSelected(0)

        background: Rectangle {
            color: ovTab.isAct ? Theme.surface : (ovTab.hovered ? Theme.surfaceSubtle : Theme.surfaceRecessed)
            border.color: ovTab.isAct ? Theme.borderStrong : Theme.border
            border.width: 1
            radius: Theme.radius

            // Funde la pestaña activa con el cuerpo de la carpeta (Región Común)
            Rectangle {
                visible: ovTab.isAct
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.leftMargin: 1
                anchors.rightMargin: 1
                height: 4
                color: Theme.surface
            }

            Rectangle {
                visible: ovTab.isAct
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                height: 3
                color: Theme.primary
            }
        }

        contentItem: ButtonLabel {
            iconName: "grid"
            iconSize: 16
            text: ghTabs.overviewLabel
            fontSize: MockState.isCaseta ? 14 : 13
            spacing: 7
            color: ovTab.isAct ? Theme.text : Theme.textSecondary
            iconColor: ovTab.isAct ? Theme.primary : Theme.textSecondary
        }
    }

    // Pestañas de los 3 invernaderos
    Repeater {
        model: MockState.revision >= 0 ? MockState.greenhouses : []

        delegate: Button {
            id: fTab
            required property var modelData
            readonly property bool isAct: fTab.modelData.id === ghTabs.selectedId
            readonly property var stInfo: MockState.getGhStatus(fTab.modelData)
            readonly property bool irrFault: fTab.modelData.pumpFault || fTab.modelData.waterCut
            readonly property bool isManual: MockState.isAnyManual(fTab.modelData)
            readonly property string effectiveVariant: ghTabs.statusMode === "irrigation"
                                                       ? (fTab.irrFault ? "crit" : "ok")
                                                       : fTab.stInfo.variant

            Layout.fillWidth: true
            Layout.fillHeight: true
            hoverEnabled: true
            onClicked: ghTabs.tabSelected(fTab.modelData.id)

            background: Rectangle {
                color: fTab.isAct ? Theme.surface : (fTab.hovered ? Theme.surfaceSubtle : Theme.surfaceRecessed)
                border.color: fTab.isAct ? Theme.borderStrong
                                         : (fTab.effectiveVariant === "crit" ? Theme.critBorder : Theme.border)
                border.width: 1
                radius: Theme.radius

                Rectangle {
                    visible: fTab.isAct
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.leftMargin: 1
                    anchors.rightMargin: 1
                    height: 4
                    color: Theme.surface
                }

                Rectangle {
                    visible: fTab.isAct
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    height: 3
                    color: fTab.effectiveVariant === "crit" ? Theme.crit
                           : (fTab.effectiveVariant === "warn" ? Theme.warn
                              : (fTab.effectiveVariant === "sensor" ? Theme.sensor : Theme.primary))
                }
            }

            contentItem: Item {
                implicitWidth: tabInnerRow.implicitWidth
                implicitHeight: tabInnerRow.implicitHeight

                Row {
                    id: tabInnerRow
                    anchors.centerIn: parent
                    spacing: 7

                    AppIcon {
                        name: ghTabs.statusIconFor(fTab.effectiveVariant)
                        size: 15
                        color: ghTabs.statusColorFor(fTab.effectiveVariant)
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        text: MockState.isCaseta ? ("Inv. " + fTab.modelData.id) : fTab.modelData.name
                        font.family: Theme.fontFamily
                        font.pixelSize: MockState.isCaseta ? 14 : 13
                        font.bold: true
                        color: fTab.isAct ? Theme.text : Theme.textSecondary
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Rectangle {
                        radius: 2
                        implicitHeight: 20
                        implicitWidth: cropLbl.implicitWidth + 10
                        anchors.verticalCenter: parent.verticalCenter
                        color: fTab.isAct ? Theme.primarySoft : Theme.surfaceSubtle
                        border.color: fTab.isAct ? Theme.primaryBorder : Theme.borderSubtle
                        border.width: 1

                        Text {
                            id: cropLbl
                            anchors.centerIn: parent
                            text: fTab.modelData.crop
                            font.family: Theme.fontFamily
                            font.pixelSize: 11
                            font.bold: true
                            color: fTab.isAct ? Theme.primary : Theme.textMuted
                        }
                    }

                    // Indicador icónico discreto si el recinto tiene equipos en manual
                    AppIcon {
                        visible: fTab.isManual
                        name: "hand"
                        size: 14
                        color: Theme.manual
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }
        }
    }
}
