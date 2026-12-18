pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../theme"
import "../state"
import "../components"

// C-04: Vista de Tendencias e Históricos Ambientales (Oficina)
ColumnLayout {
    id: trendsView
    spacing: 12

    readonly property var gh: MockState.revision >= 0 ? MockState.getGh(MockState.selectedGhId) : MockState.greenhouses[0]
    readonly property var series: MockState.buildSeriesData(gh.id, MockState.trendRange)

    function seriesStats() {
        var data = trendsView.series
        if (!data || data.length === 0) return null
        var minT = 999, maxT = -999, minN = 999, minS = 999, maxR = 0
        for (var i = 0; i < data.length; ++i) {
            if (data[i].tempInt < minT) minT = data[i].tempInt
            if (data[i].tempInt > maxT) maxT = data[i].tempInt
            if (data[i].humNorte < minN) minN = data[i].humNorte
            if (data[i].humSur < minS) minS = data[i].humSur
            if (data[i].radiacion > maxR) maxR = data[i].radiacion
        }
        return { minT: minT.toFixed(1), maxT: maxT.toFixed(1), minN: minN, minS: minS, maxR: maxR }
    }

    readonly property var stats: seriesStats()

    // Barra superior de filtros (Invernadero · Variables · Intervalo temporal)
    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: 54
        color: Theme.surface
        border.color: Theme.border
        border.width: 1
        radius: Theme.radius

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 12
            spacing: 10

            // Selector de invernadero
            Row {
                spacing: 6
                Repeater {
                    model: MockState.greenhouses
                    delegate: Button {
                        id: tGhBtn
                        required property var modelData
                        readonly property bool sel: tGhBtn.modelData.id === trendsView.gh.id
                        implicitHeight: 32
                        leftPadding: 10
                        rightPadding: 10
                        onClicked: MockState.navigate("c04", tGhBtn.modelData.id)

                        background: Rectangle {
                            radius: Theme.radiusSm
                            color: tGhBtn.sel ? Theme.primary : (tGhBtn.hovered ? Theme.surfaceRecessed : Theme.surfaceSubtle)
                            border.color: tGhBtn.sel ? Theme.primaryHover : Theme.border
                            border.width: 1
                        }
                        contentItem: Text {
                            text: "Inv. " + tGhBtn.modelData.id + " · " + tGhBtn.modelData.crop
                            font.family: Theme.fontFamily
                            font.pixelSize: 12
                            font.bold: true
                            color: tGhBtn.sel ? "#ffffff" : Theme.text
                            verticalAlignment: Text.AlignVCenter
                        }
                    }
                }
            }

            Rectangle { Layout.preferredWidth: 1; Layout.preferredHeight: 24; color: Theme.borderSubtle }

            // Conmutadores de variables con color codificado
            component VarChip: Button {
                id: vc
                property string labelText: ""
                property color dotColor: Theme.primary
                property bool active: true
                implicitHeight: 30
                leftPadding: 9
                rightPadding: 9

                background: Rectangle {
                    radius: Theme.radiusSm
                    color: vc.active ? Theme.surface : Theme.surfaceSubtle
                    border.color: vc.active ? vc.dotColor : Theme.border
                    border.width: vc.active ? 2 : 1
                    opacity: vc.active ? 1.0 : 0.65
                }
                contentItem: Row {
                    spacing: 6
                    anchors.centerIn: parent
                    Rectangle {
                        width: 9
                        height: 9
                        radius: 2
                        anchors.verticalCenter: parent.verticalCenter
                        color: vc.dotColor
                    }
                    Text {
                        text: vc.labelText
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                        font.bold: true
                        color: vc.active ? Theme.text : Theme.textMuted
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }

            Row {
                spacing: 6
                VarChip {
                    labelText: "Suelo N (%)"
                    dotColor: Theme.ok
                    active: MockState.trendShowHumNorte
                    onClicked: MockState.trendShowHumNorte = !MockState.trendShowHumNorte
                }
                VarChip {
                    labelText: "Suelo S (%)"
                    dotColor: Theme.crit
                    active: MockState.trendShowHumSur
                    onClicked: MockState.trendShowHumSur = !MockState.trendShowHumSur
                }
                VarChip {
                    labelText: "Radiación"
                    dotColor: "#b8730b"
                    active: MockState.trendShowRadiacion
                    onClicked: MockState.trendShowRadiacion = !MockState.trendShowRadiacion
                }
                VarChip {
                    labelText: "Tª Int"
                    dotColor: Theme.activeEq
                    active: MockState.trendShowTempInt
                    onClicked: MockState.trendShowTempInt = !MockState.trendShowTempInt
                }
                VarChip {
                    labelText: "Tª Ext"
                    dotColor: "#706a5f"
                    active: MockState.trendShowTempExt
                    onClicked: MockState.trendShowTempExt = !MockState.trendShowTempExt
                }
            }

            Item { Layout.fillWidth: true }

            // Selector de intervalo
            Row {
                spacing: 5
                Repeater {
                    model: [
                        { key: "24h",   label: "Últimas 24 h" },
                        { key: "7d",    label: "Últimos 7 días" },
                        { key: "empty", label: "Sin datos" }
                    ]
                    delegate: Button {
                        id: rngBtn
                        required property var modelData
                        readonly property bool sel: MockState.trendRange === rngBtn.modelData.key
                        implicitHeight: 32
                        leftPadding: 10
                        rightPadding: 10
                        onClicked: MockState.trendRange = rngBtn.modelData.key

                        background: Rectangle {
                            radius: Theme.radiusSm
                            color: rngBtn.sel ? Theme.primary : Theme.surfaceSubtle
                            border.color: rngBtn.sel ? Theme.primaryHover : Theme.border
                            border.width: 1
                        }
                        contentItem: Text {
                            text: rngBtn.modelData.label
                            font.family: Theme.fontFamily
                            font.pixelSize: 12
                            font.bold: true
                            color: rngBtn.sel ? "#ffffff" : Theme.textSecondary
                            verticalAlignment: Text.AlignVCenter
                        }
                    }
                }
            }
        }
    }

    // Cuerpo en 2 columnas a altura completa
    RowLayout {
        Layout.fillWidth: true
        Layout.fillHeight: true
        spacing: 12

        // Columna izquierda: Gráfica + tira de 4 estadísticos
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 165
            color: Theme.surface
            border.color: Theme.border
            border.width: 1
            radius: Theme.radius

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 10

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: "EVOLUCIÓN TEMPORAL — " + trendsView.gh.name.toUpperCase() + " (" + trendsView.gh.crop.toUpperCase() + ")"
                        font.family: Theme.fontFamily
                        font.pixelSize: 13
                        font.bold: true
                        font.letterSpacing: 0.4
                        color: Theme.text
                    }
                    Item { Layout.fillWidth: true }
                    Button {
                        id: adjProgBtn
                        implicitHeight: 30
                        leftPadding: 12
                        rightPadding: 12
                        onClicked: MockState.navigate("c05", trendsView.gh.id)
                        background: Rectangle {
                            radius: Theme.radiusSm
                            color: adjProgBtn.down ? Theme.primaryHover : Theme.primary
                        }
                        contentItem: Text {
                            text: "Ajustar programación"
                            font.family: Theme.fontFamily
                            font.pixelSize: 12
                            font.bold: true
                            color: "#ffffff"
                            verticalAlignment: Text.AlignVCenter
                        }
                    }
                }

                Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: Theme.borderSubtle }

                TrendsChartCanvas {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.minimumHeight: 240
                    ghId: trendsView.gh.id
                    rangeKey: MockState.trendRange
                    showHumNorte: MockState.trendShowHumNorte
                    showHumSur: MockState.trendShowHumSur
                    showRadiacion: MockState.trendShowRadiacion
                    showTempInt: MockState.trendShowTempInt
                    showTempExt: MockState.trendShowTempExt
                }

                // Tira de 4 estadísticos del intervalo
                RowLayout {
                    visible: trendsView.stats !== null
                    Layout.fillWidth: true
                    Layout.fillHeight: false
                    Layout.preferredHeight: 58
                    Layout.minimumHeight: 58
                    Layout.maximumHeight: 58
                    spacing: 8

                    component StatBox: Rectangle {
                        id: sb
                        property string lbl: ""
                        property string val: ""
                        property color valCol: Theme.text
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: Theme.radiusSm
                        color: Theme.surfaceSubtle
                        border.color: Theme.borderSubtle
                        border.width: 1

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 8
                            spacing: 2
                            Text { text: sb.lbl; font.family: Theme.fontFamily; font.pixelSize: 10; font.bold: true; color: Theme.textMuted }
                            Text { text: sb.val; font.family: Theme.monoFamily; font.pixelSize: 14; font.bold: true; color: sb.valCol }
                        }
                    }

                    StatBox {
                        lbl: "TEMPERATURA INTERIOR"
                        val: trendsView.stats ? (trendsView.stats.minT + " – " + trendsView.stats.maxT + " °C") : "--"
                    }
                    StatBox {
                        lbl: "MÍN. SUELO NORTE"
                        val: trendsView.stats ? (trendsView.stats.minN + " %") : "--"
                    }
                    StatBox {
                        lbl: "MÍN. SUELO SUR"
                        val: trendsView.stats ? (trendsView.stats.minS + " %") : "--"
                        valCol: trendsView.stats && trendsView.stats.minS < 45 ? Theme.crit : Theme.text
                    }
                    StatBox {
                        lbl: "PICO DE RADIACIÓN"
                        val: trendsView.stats ? (trendsView.stats.maxR + " W/m²") : "--"
                    }
                }
            }
        }

        // Columna derecha: Eventos sincronizados del invernadero
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 100
            color: Theme.surface
            border.color: Theme.border
            border.width: 1
            radius: Theme.radius

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 10

                Text {
                    text: "EVENTOS SINCRONIZADOS — " + trendsView.gh.name.toUpperCase()
                    font.family: Theme.fontFamily
                    font.pixelSize: 13
                    font.bold: true
                    font.letterSpacing: 0.4
                    color: Theme.text
                }

                Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: Theme.borderSubtle }

                ListView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    model: MockState.auditLog.length >= 0 ? MockState.logsForGh(trendsView.gh.id) : []

                    delegate: Rectangle {
                        id: tEvRow
                        required property var modelData
                        required property int index
                        width: ListView.view ? ListView.view.width : 350
                        implicitHeight: Math.max(36, tEvDesc.implicitHeight + 14)
                        color: tEvRow.index % 2 === 0 ? Theme.surface : Theme.surfaceSubtle

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 8
                            anchors.rightMargin: 8
                            spacing: 8

                            Text {
                                Layout.preferredWidth: 96
                                text: tEvRow.modelData.time
                                font.family: Theme.monoFamily
                                font.pixelSize: 11
                                color: Theme.textMuted
                            }
                            Text {
                                Layout.preferredWidth: 72
                                text: tEvRow.modelData.type.toUpperCase()
                                font.family: Theme.fontFamily
                                font.pixelSize: 10
                                font.bold: true
                                color: tEvRow.modelData.severity === "crit" ? Theme.crit
                                       : (tEvRow.modelData.severity === "warn" ? Theme.warn : Theme.primary)
                            }
                            Text {
                                id: tEvDesc
                                Layout.fillWidth: true
                                text: tEvRow.modelData.desc
                                font.family: Theme.fontFamily
                                font.pixelSize: 12
                                color: Theme.textSecondary
                                wrapMode: Text.WordWrap
                            }
                        }
                    }

                    ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
                }
            }
        }
    }
}
