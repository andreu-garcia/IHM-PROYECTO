pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../theme"
import "../state"

// Selector segmentado reutilizable para modularizar vistas en submódulos sin sobrecarga
Rectangle {
    id: subBar
    // Array de { key, label, icon, badgeCount, badgeVariant }
    property var tabs: []
    property string currentKey: ""
    property int buttonHeight: MockState.isCaseta ? 42 : 34
    signal tabActivated(string key)

    implicitHeight: buttonHeight + 6
    implicitWidth: row.implicitWidth + 6
    radius: Theme.radiusSm
    color: Theme.surfaceRecessed
    border.color: Theme.border
    border.width: 1

    RowLayout {
        id: row
        anchors.fill: parent
        anchors.margins: 3
        spacing: 3

        Repeater {
            model: subBar.tabs

            delegate: Button {
                id: sBtn
                required property var modelData
                readonly property bool isSel: sBtn.modelData.key === subBar.currentKey
                readonly property int bCount: sBtn.modelData.badgeCount !== undefined ? sBtn.modelData.badgeCount : 0
                readonly property string bVar: sBtn.modelData.badgeVariant !== undefined ? sBtn.modelData.badgeVariant : "neutral"

                Layout.fillWidth: true
                Layout.preferredHeight: subBar.buttonHeight
                leftPadding: 12
                rightPadding: 12
                hoverEnabled: true
                onClicked: subBar.tabActivated(sBtn.modelData.key)

                background: Rectangle {
                    radius: Theme.radiusSm
                    color: sBtn.isSel ? Theme.surface : (sBtn.hovered ? Theme.surfaceSubtle : "transparent")
                    border.color: sBtn.isSel ? Theme.borderStrong : "transparent"
                    border.width: 1
                }

                contentItem: Item {
                    implicitWidth: subInnerRow.implicitWidth
                    implicitHeight: subInnerRow.implicitHeight

                    Row {
                        id: subInnerRow
                        anchors.centerIn: parent
                        spacing: 6

                        AppIcon {
                            visible: sBtn.modelData.icon !== undefined && sBtn.modelData.icon.length > 0
                            name: sBtn.modelData.icon || ""
                            size: 15
                            color: sBtn.isSel ? Theme.primary : Theme.textSecondary
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Text {
                            text: sBtn.modelData.label
                            font.family: Theme.fontFamily
                            font.pixelSize: MockState.isCaseta ? 13 : 12
                            font.bold: true
                            color: sBtn.isSel ? Theme.text : Theme.textSecondary
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Rectangle {
                            visible: sBtn.bCount > 0
                            width: Math.max(18, bTxt.implicitWidth + 8)
                            height: 18
                            radius: 2
                            anchors.verticalCenter: parent.verticalCenter
                            color: sBtn.bVar === "crit" ? Theme.crit
                                   : (sBtn.bVar === "warn" ? Theme.warn
                                      : (sBtn.bVar === "sensor" ? Theme.sensor : Theme.primary))

                            Text {
                                id: bTxt
                                anchors.centerIn: parent
                                text: String(sBtn.bCount)
                                font.family: Theme.monoFamily
                                font.pixelSize: 10
                                font.bold: true
                                color: "#ffffff"
                            }
                        }
                    }
                }
            }
        }
    }
}
