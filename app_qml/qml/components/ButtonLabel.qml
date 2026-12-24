import QtQuick
import "../theme"

// Contenido centrado para Button (en Qt Quick Controls 2 un Row directo se alinea a la izquierda)
Item {
    id: root
    property string iconName: ""
    property string trailingIconName: ""
    property string text: ""
    property color color: "#ffffff"
    property color iconColor: color
    property int fontSize: 13
    property int iconSize: 15
    property int spacing: 6

    implicitWidth: innerRow.implicitWidth
    implicitHeight: innerRow.implicitHeight

    Row {
        id: innerRow
        anchors.centerIn: parent
        spacing: root.spacing

        AppIcon {
            visible: root.iconName.length > 0
            name: root.iconName
            size: root.iconSize
            color: root.iconColor
            anchors.verticalCenter: parent.verticalCenter
        }

        Text {
            visible: root.text.length > 0
            text: root.text
            font.family: Theme.fontFamily
            font.pixelSize: root.fontSize
            font.bold: true
            color: root.color
            anchors.verticalCenter: parent.verticalCenter
        }

        AppIcon {
            visible: root.trailingIconName.length > 0
            name: root.trailingIconName
            size: root.iconSize
            color: root.iconColor
            anchors.verticalCenter: parent.verticalCenter
        }
    }
}
