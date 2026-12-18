import QtQuick
import QtQuick.Layouts
import "../theme"

// Interruptor táctil compacto para alternar el bloque de clima entre Automático y Manual
Rectangle {
    id: sw
    property bool checked: false
    signal toggled()

    implicitHeight: 30
    implicitWidth: row.implicitWidth + 16
    radius: Theme.radiusSm
    color: checked ? Theme.manual : Theme.surface
    border.color: checked ? Theme.manual : Theme.borderStrong
    border.width: 1

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 7

        Text {
            text: "MANUAL"
            font.family: Theme.fontFamily
            font.pixelSize: 11
            font.bold: true
            font.letterSpacing: 0.4
            color: sw.checked ? "#ffffff" : Theme.textSecondary
        }

        Rectangle {
            Layout.preferredWidth: 28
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
                x: sw.checked ? 14 : 1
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
