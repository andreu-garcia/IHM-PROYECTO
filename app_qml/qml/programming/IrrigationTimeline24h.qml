pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import "../theme"
import "../state"
import "../components"

// Cronograma visual de 24 horas para verificar que no existen solapamientos entre los 6 sectores
Rectangle {
    id: tl
    property int highlightGhId: 1

    function allCycleBlocks() {
        var blocks = []
        var ghs = MockState.greenhouses
        for (var i = 0; i < ghs.length; ++i) {
            var g = ghs[i]
            for (var j = 0; j < g.sectors.length; ++j) {
                var sec = g.sectors[j]
                for (var c = 0; c < sec.cycles.length; ++c) {
                    var cy = sec.cycles[c]
                    var startMin = MockState.timeToMin(cy.start)
                    blocks.push({
                        ghId: g.id,
                        label: "Inv. " + g.id + " · " + sec.id + " (" + cy.start + ", " + cy.duration + "m)",
                        leftFrac: Math.max(0, Math.min(1, startMin / 1440.0)),
                        widthFrac: Math.max(0.01, Math.min(0.25, cy.duration / 1440.0))
                    })
                }
            }
        }
        return blocks
    }

    implicitHeight: 74
    radius: Theme.radiusSm
    color: Theme.surfaceSubtle
    border.color: Theme.borderSubtle
    border.width: 1

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 10
        spacing: 6

        RowLayout {
            Layout.fillWidth: true
            spacing: 6
            AppIcon { name: "clock"; size: 13; color: Theme.primary }
            Text {
                text: "CRONOGRAMA 24 H"
                font.family: Theme.fontFamily
                font.pixelSize: 10
                font.bold: true
                font.letterSpacing: 0.4
                color: Theme.textMuted
            }
            Item { Layout.fillWidth: true }
            Text {
                text: "Verde: Inv. " + tl.highlightGhId + " · Gris: otros"
                font.family: Theme.fontFamily
                font.pixelSize: 10
                color: Theme.textMuted
            }
        }

        Rectangle {
            id: track
            Layout.fillWidth: true
            Layout.preferredHeight: 20
            radius: 2
            color: "#dcd6c9"
            clip: true

            Repeater {
                model: MockState.revision >= 0 ? tl.allCycleBlocks() : []

                delegate: Rectangle {
                    id: blk
                    required property var modelData
                    x: track.width * blk.modelData.leftFrac
                    y: 2
                    width: Math.max(8, track.width * blk.modelData.widthFrac)
                    height: track.height - 4
                    radius: 2
                    color: blk.modelData.ghId === tl.highlightGhId ? Theme.primary : "#8f8778"
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Text { text: "00:00"; font.family: Theme.monoFamily; font.pixelSize: 10; color: Theme.textMuted }
            Item { Layout.fillWidth: true }
            Text { text: "06:00"; font.family: Theme.monoFamily; font.pixelSize: 10; color: Theme.textMuted }
            Item { Layout.fillWidth: true }
            Text { text: "12:00"; font.family: Theme.monoFamily; font.pixelSize: 10; color: Theme.textMuted }
            Item { Layout.fillWidth: true }
            Text { text: "18:00"; font.family: Theme.monoFamily; font.pixelSize: 10; color: Theme.textMuted }
            Item { Layout.fillWidth: true }
            Text { text: "24:00"; font.family: Theme.monoFamily; font.pixelSize: 10; color: Theme.textMuted }
        }
    }
}
