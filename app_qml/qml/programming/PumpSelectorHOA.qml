import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../theme"
import "../state"

// Selector industrial HOA de 3 posiciones para la bomba de riego: Parada | Automático | En marcha
Rectangle {
    id: hoa
    // "off" | "auto" | "on"
    property string stateKey: "auto"
    property bool faultBlocked: false
    property int buttonHeight: MockState.isCaseta ? Theme.touchMin : 38
    signal choiceSelected(string choice)

    implicitHeight: buttonHeight + 6
    implicitWidth: row.implicitWidth + 6
    color: Theme.surfaceRecessed
    border.color: Theme.borderStrong
    border.width: 1
    radius: Theme.radiusSm

    RowLayout {
        id: row
        anchors.fill: parent
        anchors.margins: 3
        spacing: 3

        Button {
            id: offBtn
            Layout.fillWidth: true
            Layout.preferredHeight: hoa.buttonHeight
            leftPadding: 14
            rightPadding: 14
            onClicked: hoa.choiceSelected("off")

            background: Rectangle {
                radius: Theme.radiusSm
                color: hoa.stateKey === "off"
                       ? Theme.crit
                       : (offBtn.hovered ? Theme.surface : "transparent")
                border.color: hoa.stateKey === "off" ? Theme.crit : "transparent"
                border.width: 1
            }

            contentItem: Text {
                text: "Parada"
                font.family: Theme.fontFamily
                font.pixelSize: MockState.isCaseta ? 13 : 12
                font.bold: true
                color: hoa.stateKey === "off" ? "#ffffff" : Theme.textSecondary
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }

        Button {
            id: autoBtn
            Layout.fillWidth: true
            Layout.preferredHeight: hoa.buttonHeight
            leftPadding: 14
            rightPadding: 14
            onClicked: hoa.choiceSelected("auto")

            background: Rectangle {
                radius: Theme.radiusSm
                color: hoa.stateKey === "auto"
                       ? Theme.primary
                       : (autoBtn.hovered ? Theme.surface : "transparent")
                border.color: hoa.stateKey === "auto" ? Theme.primaryHover : "transparent"
                border.width: 1
            }

            contentItem: Text {
                text: "Automático"
                font.family: Theme.fontFamily
                font.pixelSize: MockState.isCaseta ? 13 : 12
                font.bold: true
                color: hoa.stateKey === "auto" ? "#ffffff" : Theme.textSecondary
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }

        Button {
            id: onBtn
            enabled: !hoa.faultBlocked
            Layout.fillWidth: true
            Layout.preferredHeight: hoa.buttonHeight
            leftPadding: 14
            rightPadding: 14
            onClicked: hoa.choiceSelected("on")

            background: Rectangle {
                radius: Theme.radiusSm
                color: !onBtn.enabled ? Theme.surfaceSubtle
                       : (hoa.stateKey === "on"
                          ? Theme.activeEq
                          : (onBtn.hovered ? Theme.surface : "transparent"))
                border.color: hoa.stateKey === "on" ? Theme.activeEqHover : "transparent"
                border.width: 1
            }

            contentItem: Text {
                text: "En marcha"
                font.family: Theme.fontFamily
                font.pixelSize: MockState.isCaseta ? 13 : 12
                font.bold: true
                color: !onBtn.enabled ? Theme.textMuted
                       : (hoa.stateKey === "on" ? "#ffffff" : Theme.textSecondary)
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }
    }
}
