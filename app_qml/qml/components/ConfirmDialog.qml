import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../theme"

// C-06: Diálogo modal transversal de confirmación crítica (RNF-04 / CU-04)
Dialog {
    id: dlg
    modal: true
    anchors.centerIn: parent
    width: Math.min(470, parent ? parent.width - 32 : 450)
    padding: 0
    closePolicy: Popup.CloseOnEscape

    property string dialogTitle: "Confirmación requerida"
    property string messageText: ""
    property string summaryText: ""
    property string confirmLabel: "Confirmar"
    property color confirmColor: Theme.primary

    signal confirmed()

    background: Rectangle {
        color: Theme.surface
        border.color: Theme.borderStrong
        border.width: 2
        radius: Theme.radius

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            height: 4
            color: dlg.confirmColor
        }
    }

    contentItem: ColumnLayout {
        spacing: 0

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 50
            color: Theme.surfaceSubtle

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 16
                anchors.rightMargin: 16
                spacing: 10

                AppIcon {
                    name: dlg.confirmColor === Theme.crit ? "alert" : "shield"
                    size: 20
                    color: dlg.confirmColor
                }

                Text {
                    text: dlg.dialogTitle
                    font.family: Theme.fontFamily
                    font.pixelSize: 15
                    font.bold: true
                    color: Theme.text
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                }
            }

            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: 1
                color: Theme.borderSubtle
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.margins: 16
            spacing: 10

            Text {
                Layout.fillWidth: true
                text: dlg.messageText
                wrapMode: Text.WordWrap
                font.family: Theme.fontFamily
                font.pixelSize: 13
                color: Theme.textSecondary
            }

            Rectangle {
                visible: dlg.summaryText.length > 0
                Layout.fillWidth: true
                implicitHeight: sumTxt.implicitHeight + 20
                color: Theme.surfaceSubtle
                border.color: Theme.border
                border.width: 1
                radius: Theme.radiusSm

                Text {
                    id: sumTxt
                    anchors.fill: parent
                    anchors.margins: 10
                    text: dlg.summaryText
                    wrapMode: Text.WordWrap
                    font.family: Theme.fontFamily
                    font.pixelSize: 13
                    color: Theme.text
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 56
            color: Theme.surfaceSubtle

            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                height: 1
                color: Theme.borderSubtle
            }

            RowLayout {
                anchors.right: parent.right
                anchors.rightMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8

                Button {
                    id: cancelBtn
                    implicitHeight: 38
                    leftPadding: 14
                    rightPadding: 14
                    onClicked: dlg.reject()
                    background: Rectangle {
                        radius: Theme.radiusSm
                        color: cancelBtn.down ? Theme.surfaceRecessed : Theme.surface
                        border.color: Theme.borderStrong
                        border.width: 2
                    }
                    contentItem: Text {
                        text: "Cancelar"
                        font.family: Theme.fontFamily
                        font.pixelSize: 13
                        font.bold: true
                        color: Theme.text
                        verticalAlignment: Text.AlignVCenter
                        horizontalAlignment: Text.AlignHCenter
                    }
                }

                Button {
                    id: okBtn
                    implicitHeight: 38
                    leftPadding: 16
                    rightPadding: 16
                    onClicked: {
                        dlg.confirmed()
                        dlg.accept()
                    }
                    background: Rectangle {
                        radius: Theme.radiusSm
                        color: dlg.confirmColor
                        border.color: Qt.darker(dlg.confirmColor, 1.2)
                        border.width: 2
                    }
                    contentItem: ButtonLabel {
                        iconName: "check"
                        iconSize: 15
                        text: dlg.confirmLabel
                        fontSize: 13
                        color: "#ffffff"
                    }
                }
            }
        }
    }
}
