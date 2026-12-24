import QtQuick
import QtQuick.Layouts
import "../theme"
import "../components"
import "../state"

// Interruptor táctil con icono para alternar el clima entre Automático y Manual (RNF-01: altura táctil)
Rectangle {
    id: sw
    property bool checked: false
    signal toggled()

    implicitHeight: MockState.isCaseta ? 40 : 34
    implicitWidth: row.implicitWidth + 20
    radius: Theme.radiusSm
    color: checked ? Theme.manual : Theme.surface
    border.color: checked ? Theme.manual : Theme.borderStrong
    border.width: 1

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 7

        AppIcon {
            name: sw.checked ? "hand" : "auto"
            size: 15
            color: sw.checked ? "#ffffff" : Theme.primary
        }

        Text {
            text: sw.checked ? "MANUAL" : "AUTO"
            font.family: Theme.fontFamily
            font.pixelSize: 12
            font.bold: true
            font.letterSpacing: 0.4
            color: sw.checked ? "#ffffff" : Theme.text
        }

        Rectangle {
            Layout.preferredWidth: 30
            Layout.preferredHeight: 16
            radius: 2
            color: sw.checked ? "#7c2d09" : Theme.surfaceRecessed
            border.color: sw.checked ? "#f1a880" : Theme.borderStrong
            border.width: 1

            Rectangle {
                width: 12
                height: 12
                radius: 1
                y: 1
                x: sw.checked ? 16 : 1
                color: sw.checked ? "#ffffff" : Theme.textMuted

                Behavior on x { NumberAnimation { duration: 120; easing.type: Easing.InOutQuad } }
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: sw.toggled()
    }
}
