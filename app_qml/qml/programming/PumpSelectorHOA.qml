import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../theme"
import "../state"
import "../components"

// Selector industrial HOA de 3 posiciones con iconos: Parada | Auto | Marcha
Rectangle {
    id: hoa
    // "off" | "auto" | "on"
    property string stateKey: "auto"
    property bool faultBlocked: false
    property int buttonHeight: MockState.isCaseta ? Theme.touchMin : 36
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
            leftPadding: 12
            rightPadding: 12
            onClicked: hoa.choiceSelected("off")

            background: Rectangle {
                radius: Theme.radiusSm
                color: hoa.stateKey === "off"
                       ? Theme.crit
                       : (offBtn.hovered ? Theme.surface : "transparent")
                border.color: hoa.stateKey === "off" ? Theme.crit : "transparent"
                border.width: 1
            }

            contentItem: ButtonLabel {
                iconName: "stop"
                iconSize: 13
                text: "Parada"
                fontSize: MockState.isCaseta ? 13 : 12
                color: hoa.stateKey === "off" ? "#ffffff" : Theme.textSecondary
            }
        }

        Button {
            id: autoBtn
            Layout.fillWidth: true
            Layout.preferredHeight: hoa.buttonHeight
            leftPadding: 12
            rightPadding: 12
            onClicked: hoa.choiceSelected("auto")

            background: Rectangle {
                radius: Theme.radiusSm
                color: hoa.stateKey === "auto"
                       ? Theme.primary
                       : (autoBtn.hovered ? Theme.surface : "transparent")
                border.color: hoa.stateKey === "auto" ? Theme.primaryHover : "transparent"
                border.width: 1
            }

            contentItem: ButtonLabel {
                iconName: "auto"
                iconSize: 14
                text: "Auto"
                fontSize: MockState.isCaseta ? 13 : 12
                color: hoa.stateKey === "auto" ? "#ffffff" : Theme.textSecondary
            }
        }

        Button {
            id: onBtn
            enabled: !hoa.faultBlocked
            Layout.fillWidth: true
            Layout.preferredHeight: hoa.buttonHeight
            leftPadding: 12
            rightPadding: 12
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

            contentItem: ButtonLabel {
                iconName: "play"
                iconSize: 13
                text: "Marcha"
                fontSize: MockState.isCaseta ? 13 : 12
                color: !onBtn.enabled ? Theme.textMuted
                       : (hoa.stateKey === "on" ? "#ffffff" : Theme.textSecondary)
            }
        }
    }
}
