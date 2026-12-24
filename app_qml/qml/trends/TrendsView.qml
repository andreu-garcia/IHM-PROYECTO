pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../theme"
import "../state"
import "../components"

// C-04: Vista de Tendencias e Históricos Ambientales (Oficina)
// Usa GreenhouseTabs arriba (consistencia interna) y panel lateral de eventos opcional (sin sobrecarga por defecto).
ColumnLayout {
    id: trendsView
    spacing: 0

    readonly property var gh: MockState.revision >= 0 ? MockState.getGh(MockState.selectedGhId) : MockState.greenhouses[0]
    readonly property var series: MockState.buildSeriesData(gh.id, MockState.trendRange)
    readonly property var ghLogs: MockState.auditLog.length >= 0 ? MockState.logsForGh(gh.id) : []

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

    // Misma barra de pestañas por invernadero que Supervisión y Programación
    GreenhouseTabs {
        selectedId: trendsView.gh.id
        showOverviewTab: false
        onTabSelected: function(tabId) { MockState.navigate("c04", tabId) }
    }

    // Cuerpo de carpeta (Región Común)
    Rectangle {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.topMargin: -2
        color: Theme.surface
        border.color: Theme.borderStrong
        border.width: 1
        radius: Theme.radius

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 14
            spacing: 12

            // Barra despejada de variables + intervalo + acciones
            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                component VarChip: Button {
                    id: vc
                    property string labelText: ""
                    property color dotColor: Theme.primary
                    property bool active: true
                    implicitHeight: 32
                    leftPadding: 10
                    rightPadding: 10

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
                            font.pixelSize: 12
                            font.bold: true
                            color: vc.active ? Theme.text : Theme.textMuted
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }

                Row {
                    spacing: 6
                    VarChip { labelText: "Suelo N"; dotColor: Theme.ok; active: MockState.trendShowHumNorte; onClicked: MockState.trendShowHumNorte = !MockState.trendShowHumNorte }
                    VarChip { labelText: "Suelo S"; dotColor: Theme.crit; active: MockState.trendShowHumSur; onClicked: MockState.trendShowHumSur = !MockState.trendShowHumSur }
                    VarChip { labelText: "Sol"; dotColor: "#b8730b"; active: MockState.trendShowRadiacion; onClicked: MockState.trendShowRadiacion = !MockState.trendShowRadiacion }
                    VarChip { labelText: "Tª Int"; dotColor: Theme.activeEq; active: MockState.trendShowTempInt; onClicked: MockState.trendShowTempInt = !MockState.trendShowTempInt }
                    VarChip { labelText: "Tª Ext"; dotColor: "#706a5f"; active: MockState.trendShowTempExt; onClicked: MockState.trendShowTempExt = !MockState.trendShowTempExt }
                }

                Item { Layout.fillWidth: true }

                // Selector de intervalo
                Row {
                    spacing: 4
                    Repeater {
                        model: [
                            { key: "24h",   label: "24 h" },
                            { key: "7d",    label: "7 días" },
                            { key: "empty", label: "Sin datos" }
                        ]
                        delegate: Button {
                            id: rngBtn
                            required property var modelData
                            readonly property bool sel: MockState.trendRange === rngBtn.modelData.key
                            implicitHeight: 32
                            leftPadding: 11
                            rightPadding: 11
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

                // Botón modular para mostrar/ocultar eventos sincronizados
                Button {
                    id: evToggleBtn
                    implicitHeight: 32
                    leftPadding: 10
                    rightPadding: 10
                    onClicked: MockState.trendsShowEvents = !MockState.trendsShowEvents

                    background: Rectangle {
                        radius: Theme.radiusSm
                        color: MockState.trendsShowEvents ? Theme.primarySoft : Theme.surfaceSubtle
                        border.color: MockState.trendsShowEvents ? Theme.primaryBorder : Theme.borderStrong
                        border.width: 1
                    }
                    contentItem: ButtonLabel {
                        iconName: "list"
                        iconSize: 14
                        text: "Eventos (" + trendsView.ghLogs.length + ")"
                        fontSize: 12
                        color: MockState.trendsShowEvents ? Theme.primary : Theme.text
                    }
                }

                Button {
                    id: adjProgBtn
                    implicitHeight: 32
                    leftPadding: 12
                    rightPadding: 12
                    onClicked: MockState.navigate("c05", trendsView.gh.id)

                    background: Rectangle {
                        radius: Theme.radiusSm
                        color: adjProgBtn.down ? Theme.primaryHover : Theme.primary
                    }
                    contentItem: ButtonLabel {
                        iconName: "calendar"
                        iconSize: 14
                        text: "Programar"
                        fontSize: 12
                        color: "#ffffff"
                    }
                }
            }

            // Área principal: Gráfica a ancho completo + panel lateral opcional de eventos
            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 12

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.preferredWidth: 165
                    spacing: 10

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

                    // Tira compacta de 4 estadísticos con iconos
                    RowLayout {
                        visible: trendsView.stats !== null
                        Layout.fillWidth: true
                        Layout.preferredHeight: 54
                        Layout.minimumHeight: 54
                        Layout.maximumHeight: 54
                        spacing: 8

                        component StatBox: Rectangle {
                            id: sb
                            property string iconName: ""
                            property color iconCol: Theme.primary
                            property string lbl: ""
                            property string val: ""
                            property color valCol: Theme.text
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            radius: Theme.radiusSm
                            color: Theme.surfaceSubtle
                            border.color: Theme.borderSubtle
                            border.width: 1

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 10
                                anchors.rightMargin: 10
                                spacing: 8
                                AppIcon { name: sb.iconName; size: 18; color: sb.iconCol }
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 1
                                    Text { text: sb.lbl; font.family: Theme.fontFamily; font.pixelSize: 10; font.bold: true; color: Theme.textMuted }
                                    Text { text: sb.val; font.family: Theme.monoFamily; font.pixelSize: 14; font.bold: true; color: sb.valCol }
                                }
                            }
                        }

                        StatBox {
                            iconName: "thermometer"; iconCol: Theme.activeEq
                            lbl: "Tª INTERIOR"
                            val: trendsView.stats ? (trendsView.stats.minT + "–" + trendsView.stats.maxT + " °C") : "--"
                        }
                        StatBox {
                            iconName: "soil"; iconCol: Theme.ok
                            lbl: "MÍN. NORTE"
                            val: trendsView.stats ? (trendsView.stats.minN + " %") : "--"
                        }
                        StatBox {
                            iconName: "soil"; iconCol: Theme.crit
                            lbl: "MÍN. SUR"
                            val: trendsView.stats ? (trendsView.stats.minS + " %") : "--"
                            valCol: trendsView.stats && trendsView.stats.minS < 45 ? Theme.crit : Theme.text
                        }
                        StatBox {
                            iconName: "sun"; iconCol: Theme.warn
                            lbl: "PICO SOLAR"
                            val: trendsView.stats ? (trendsView.stats.maxR + " W/m²") : "--"
                        }
                    }
                }

                // Panel lateral opcional de eventos sincronizados (visible solo bajo demanda)
                Rectangle {
                    visible: MockState.trendsShowEvents
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.preferredWidth: 85
                    Layout.minimumWidth: 280
                    color: Theme.surfaceSubtle
                    border.color: Theme.border
                    border.width: 1
                    radius: Theme.radiusSm

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 8

                        RowLayout {
                            Layout.fillWidth: true
                            AppIcon { name: "list"; size: 15; color: Theme.primary }
                            Text {
                                text: "EVENTOS — " + trendsView.gh.code
                                font.family: Theme.fontFamily
                                font.pixelSize: 12
                                font.bold: true
                                color: Theme.text
                            }
                            Item { Layout.fillWidth: true }
                        }

                        Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: Theme.borderSubtle }

                        ListView {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            clip: true
                            model: trendsView.ghLogs

                            delegate: Rectangle {
                                id: tEvRow
                                required property var modelData
                                required property int index
                                width: ListView.view ? ListView.view.width : 280
                                implicitHeight: Math.max(36, tEvDesc.implicitHeight + 12)
                                color: tEvRow.index % 2 === 0 ? Theme.surface : Theme.surfaceSubtle

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 8
                                    anchors.rightMargin: 8
                                    spacing: 8

                                    Text {
                                        Layout.preferredWidth: 86
                                        text: tEvRow.modelData.time
                                        font.family: Theme.monoFamily
                                        font.pixelSize: 10
                                        color: Theme.textMuted
                                    }
                                    Text {
                                        id: tEvDesc
                                        Layout.fillWidth: true
                                        text: tEvRow.modelData.desc
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 11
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
    }
}
