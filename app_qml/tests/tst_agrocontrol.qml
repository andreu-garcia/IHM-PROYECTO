import QtQuick
import QtQuick.Controls
import QtTest
import "../qml/theme"
import "../qml/state"
import "../qml/components"
import "../qml/alarms"
import "../qml/supervision"
import "../qml/trends"
import "../qml/programming"

Item {
    id: testRoot
    width: 1366
    height: 820

    // Contenedor de pruebas que replica el viewport real de Main.qml
    Rectangle {
        id: viewport
        width: MockState.isCaseta ? 1024 : 1366
        height: MockState.isCaseta ? 600 : 780
        color: Theme.bg
        clip: true

        TopBar {
            id: topBar
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
        }

        AlarmBanner {
            id: alarmBanner
            anchors.top: topBar.bottom
            anchors.left: parent.left
            anchors.right: parent.right
        }

        Item {
            id: contentHost
            anchors.top: alarmBanner.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: MockState.isCaseta ? 10 : 14

            SupervisionView {
                id: supView
                anchors.fill: parent
                visible: MockState.currentView === "c01"
            }

            GreenhouseDetailView {
                id: detView
                anchors.fill: parent
                visible: MockState.currentView === "c02"
            }

            AlarmsView {
                id: almView
                anchors.fill: parent
                visible: MockState.currentView === "c03"
            }

            TrendsView {
                id: trView
                anchors.fill: parent
                visible: MockState.currentView === "c04"
            }

            IrrigationProgrammingView {
                id: progView
                anchors.fill: parent
                visible: MockState.currentView === "c05"
            }
        }
    }

    TestCase {
        id: tc
        name: "AgroControlRedesignTests"
        when: windowShown

        property int confirmCount: 0
        property var lastConfirmCallback: null

        Connections {
            target: MockState
            function onConfirmRequested(title, message, summary, confirmLabel, confirmTone, callback) {
                tc.confirmCount += 1
                tc.lastConfirmCallback = callback
            }
        }

        function init() {
            MockState.resetDemo()
            MockState.setPlatform("caseta")
            MockState.navigate("c01", 1)
            MockState.alarmsSubTab = "active"
            MockState.detailSubTab = "actuators"
            MockState.programmingSubTab = "irrigation"
            MockState.supervisionDockTab = "irrigation"
            MockState.supervisionDockExpanded = true
            MockState.trendsShowEvents = false
            confirmCount = 0
            lastConfirmCallback = null
            wait(20)
        }

        function findButtons(rootItem, out) {
            if (!rootItem || !rootItem.visible) return
            var typeStr = rootItem.toString()
            if ((typeStr.indexOf("Button_QMLTYPE") >= 0 || typeStr.indexOf("QQuickButton") >= 0) && typeStr.indexOf("ButtonLabel") < 0 && rootItem.height > 0 && rootItem.width > 0) {
                out.push(rootItem)
            }
            var kids = rootItem.children
            for (var i = 0; i < kids.length; ++i) {
                findButtons(kids[i], out)
            }
        }

        function findAllByTypeName(rootItem, substr, out) {
            if (!rootItem) return
            if (rootItem.toString().indexOf(substr) >= 0) {
                out.push(rootItem)
            }
            var kids = rootItem.children
            for (var i = 0; i < kids.length; ++i) {
                findAllByTypeName(kids[i], substr, out)
            }
        }

        // 1. Modularidad en Caseta: Nivel 1 (Resumen) -> Nivel 2 (Detalle de 1 invernadero)
        function test_caseta_modular_flow() {
            MockState.setPlatform("caseta")
            MockState.navigate("c01")
            wait(20)

            compare(MockState.currentView, "c01")
            verify(supView.visible, "La vista Resumen (C-01) debe estar visible en Caseta")
            verify(!detView.visible, "La vista Detalle (C-02) no debe estar visible en Resumen")

            // Al seleccionar el Invernadero 2, abre SOLO el detalle del Invernadero 2
            MockState.navigate("c02", 2)
            wait(20)
            compare(MockState.currentView, "c02")
            compare(MockState.selectedGhId, 2)
            verify(detView.visible, "La vista Detalle individual debe abrirse en Caseta")
            compare(detView.gh.id, 2)
            compare(detView.gh.name, "Invernadero 2")

            // Volver a Resumen (pestaña 0)
            MockState.navigate("c01")
            wait(20)
            compare(MockState.currentView, "c01")
            verify(supView.visible)
        }

        // 2. Consistencia interna: GreenhouseTabs presente en Supervisión, Detalle, Tendencias y Programación
        function test_internal_consistency_tabs() {
            var tabsSup = []
            findAllByTypeName(supView, "GreenhouseTabs", tabsSup)
            verify(tabsSup.length >= 1, "SupervisionView debe usar GreenhouseTabs")

            var tabsDet = []
            findAllByTypeName(detView, "GreenhouseTabs", tabsDet)
            verify(tabsDet.length >= 1, "GreenhouseDetailView debe usar GreenhouseTabs")

            var tabsTr = []
            findAllByTypeName(trView, "GreenhouseTabs", tabsTr)
            verify(tabsTr.length >= 1, "TrendsView debe usar GreenhouseTabs")

            var tabsProg = []
            findAllByTypeName(progView, "GreenhouseTabs", tabsProg)
            verify(tabsProg.length >= 1, "IrrigationProgrammingView debe usar GreenhouseTabs")
        }

        // 3. Iconografía: AppIcon está integrado en TopBar, Supervision, Detail, Alarms, Trends y Programming
        function test_visual_icons_present() {
            var iconsTop = []
            findAllByTypeName(topBar, "AppIcon", iconsTop)
            verify(iconsTop.length >= 6, "TopBar debe incluir iconos de navegación y LCD exterior")

            var iconsSup = []
            findAllByTypeName(supView, "AppIcon", iconsSup)
            verify(iconsSup.length >= 10, "SupervisionView debe emplear iconos visuales")

            MockState.navigate("c02", 1)
            wait(20)
            var iconsDet = []
            findAllByTypeName(detView, "AppIcon", iconsDet)
            verify(iconsDet.length >= 8, "GreenhouseDetailView debe emplear iconos visuales")
        }

        // 4. RNF-01 en Caseta: zonas táctiles principales >= 48px sin recorte en 1024x600
        function test_caseta_touch_targets_and_bounds() {
            MockState.setPlatform("caseta")
            MockState.navigate("c02", 3)
            MockState.setClimateMode(3, "manual")
            wait(30)

            compare(viewport.width, 1024)
            compare(viewport.height, 600)

            var btns = []
            findButtons(detView, btns)
            verify(btns.length >= 7, "Deben existir pestañas y botones táctiles en detalle de Caseta")

            // Verificar que los botones de acción dentro del cuerpo (excluyendo pestañas de 44-48px) cumplen >= 48px
            var actionBtnsChecked = 0
            for (var i = 0; i < btns.length; ++i) {
                var b = btns[i]
                var mapped = b.mapToItem(viewport, 0, 0)
                verify(mapped.x >= 0 && mapped.x + b.width <= viewport.width + 1,
                       "Botón fuera de ancho 1024: " + mapped.x + " + " + b.width)
                verify(mapped.y >= 0 && mapped.y + b.height <= viewport.height + 1,
                       "Botón fuera de alto 600: " + mapped.y + " + " + b.height)
                if (mapped.y > 140) {
                    verify(b.height >= 48, "Botón de acción en Caseta menor de 48px: " + b.height)
                    actionBtnsChecked++
                }
            }
            verify(actionBtnsChecked >= 4, "Se deben validar al menos 4 botones táctiles (3 actuadores + ir a riego)")
        }

        // 5. Modularidad en Oficina: submódulos alternables sin sobrecarga
        function test_oficina_submodules() {
            MockState.setPlatform("oficina")
            MockState.navigate("c01")
            wait(20)

            // Dock único en Supervisión: alterna entre Riego y Actividad y es plegable
            compare(MockState.supervisionDockTab, "irrigation")
            MockState.supervisionDockTab = "activity"
            compare(MockState.supervisionDockTab, "activity")
            MockState.supervisionDockExpanded = false
            compare(MockState.supervisionDockExpanded, false)

            // Detalle: submódulos Actuadores vs Actividad
            MockState.navigate("c02", 1)
            wait(20)
            compare(MockState.detailSubTab, "actuators")
            MockState.detailSubTab = "activity"
            compare(MockState.detailSubTab, "activity")

            // Alarmas: submódulos Activas vs Histórico
            MockState.navigate("c03")
            wait(20)
            compare(MockState.alarmsSubTab, "active")
            MockState.alarmsSubTab = "history"
            compare(MockState.alarmsSubTab, "history")

            // Tendencias: eventos sincronizados ocultos por defecto, activables bajo demanda
            MockState.navigate("c04", 1)
            wait(20)
            compare(MockState.trendsShowEvents, false)
            MockState.trendsShowEvents = true
            compare(MockState.trendsShowEvents, true)

            // Programación: submódulos Riego vs Consignas Climáticas
            MockState.navigate("c05", 1)
            wait(20)
            compare(MockState.programmingSubTab, "irrigation")
            MockState.programmingSubTab = "climate"
            compare(MockState.programmingSubTab, "climate")
        }

        // 6. Alarmas, salto contextual (RF-16) y resolución desde Caseta y Oficina (RNF-04)
        function test_alarms_contextual_jump_and_remote_confirm() {
            // Caso Caseta: helada en Inv. 3 -> salto contextual abre C-02 Inv. 3 directamente
            MockState.setPlatform("caseta")
            MockState.toggleDemoFault("helada")
            wait(20)
            verify(alarmBanner.visible, "El banner de alarma debe mostrarse ante helada")
            compare(MockState.activeAlarms.length, 1)

            MockState.jumpToAlarmControl(MockState.activeAlarms[0])
            wait(20)
            compare(MockState.currentView, "c02")
            compare(MockState.selectedGhId, 3)

            // En Caseta el accionamiento es inmediato (sin confirmación remota)
            MockState.requestActuatorToggle(3, "calefaccion")
            compare(confirmCount, 0)
            compare(MockState.getGh(3).actuators.calefaccion.on, true)
            compare(MockState.faultHelada, false)

            // Caso Oficina: cambio remoto SIEMPRE exige confirmación (RNF-04)
            MockState.resetDemo()
            MockState.setPlatform("oficina")
            MockState.navigate("c02", 1)
            wait(20)
            MockState.requestActuatorToggle(1, "ventanas")
            compare(confirmCount, 1)
            compare(MockState.getGh(1).actuators.ventanas.on, false) // aún no aplicado hasta confirmar
            verify(lastConfirmCallback !== null)
            lastConfirmCallback()
            compare(MockState.getGh(1).actuators.ventanas.on, true)
        }

        // 7. Validación de programación de riego (anti-solapamiento) y consignas climáticas
        function test_programming_validations() {
            MockState.setPlatform("oficina")
            // Solapamiento con Inv 1 Sector Norte (07:00, 15 min)
            var badOverlap = MockState.requestAddIrrigationCycle(1, "Sur", "07:05", 15, 65, "L-M-X-J-V-S-D")
            compare(badOverlap.ok, false)

            // Horario válido sin solapamiento
            var goodCycle = MockState.requestAddIrrigationCycle(1, "Sur", "18:30", 15, 65, "L-M-X-J-V-S-D")
            compare(goodCycle.ok, true)
            compare(confirmCount, 1)
            lastConfirmCallback()
            compare(MockState.getGh(1).sectors[1].cycles.length, 2)

            // Consignas incoherentes (calefacción >= ventilación)
            var badClimate = MockState.requestSaveClimateSetpoints(1, 28, 2, 26, 780, 80)
            compare(badClimate.ok, false)

            // Consignas válidas
            var goodClimate = MockState.requestSaveClimateSetpoints(1, 11, 2, 27, 760, 80)
            compare(goodClimate.ok, true)
            compare(confirmCount, 2)
            lastConfirmCallback()
            compare(MockState.getGh(1).setpoints.minHeat, 11)
        }

        // 8. Sensor sin datos (RF-04): nunca muestra 0 °C ni dispara helada
        function test_sensor_fault_no_zero_false_frost() {
            MockState.toggleDemoFault("sensor")
            wait(20)
            var gh2 = MockState.getGh(2)
            compare(gh2.tempValid, false)
            compare(MockState.getGhStatus(gh2).variant, "sensor")
            compare(MockState.faultHelada, false)
            verify(gh2.lastValidTemp > 20, "Debe conservar la última lectura válida")
        }
    }
}
