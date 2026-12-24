pragma Singleton
import QtQuick

// Estado de demostración para el prototipo navegable (Entrega 4, sin lógica C++ de simulador).
// En Entrega 5 estas propiedades se conectarán al simulador C++ oficial.
QtObject {
    id: root

    // Plataforma activa: "caseta" (1024x600) | "oficina" (1920x1080)
    property string platform: "caseta"
    readonly property bool isCaseta: platform === "caseta"

    // Vista actual: "c01" | "c02" | "c03" | "c04" | "c05"
    property string currentView: "c01"
    property int selectedGhId: 1
    property int focusGhId: -1

    // Datos exteriores de muestra
    property real exteriorTemp: 14.2
    property int exteriorHumidity: 58
    property int exteriorRadiation: 420
    property string clockText: "07:45"

    // Indicadores de fallos simulados en el prototipo
    property bool faultPreAlerta: false
    property bool faultHelada: false
    property bool faultBomba: false
    property bool faultCorteAgua: false
    property bool faultSensorSinDatos: false

    // Estado derivado para equipos en modo manual (usado por TopBar RF-15)
    property int manualActuatorCount: 0
    property int firstManualGhId: 1

    // Filtro de auditoría en C-03 Oficina: "all" | "alarms" | "1" | "2" | "3"
    property string auditFilter: "all"
    property bool showCasetaHistory: false
    // Submódulos activos (evitan sobrecarga de información en una sola pantalla)
    property string alarmsSubTab: "active"       // "active" | "history"
    property string detailSubTab: "actuators"    // "actuators" | "activity"
    property string programmingSubTab: "irrigation" // "irrigation" | "climate"
    property string supervisionDockTab: "irrigation" // "irrigation" | "activity"
    property bool supervisionDockExpanded: true
    property bool trendsShowEvents: false

    // Estado de tendencias e históricos (C-04)
    property string trendRange: "24h"
    property bool trendShowHumNorte: true
    property bool trendShowHumSur: true
    property bool trendShowRadiacion: true
    property bool trendShowTempInt: true
    property bool trendShowTempExt: false

    // Lista de alarmas activas y pendientes de revisión
    property var activeAlarms: []

    // Historial auditable de muestra (en Entrega 5 vendrá de SQLite)
    property var auditLog: [
        { time: "Hoy 07:00:00",  ghId: 1, type: "Riego",      severity: "info", desc: "Riego programado completado en Sector Norte (15 min)." },
        { time: "Hoy 07:20:00",  ghId: 1, type: "Riego",      severity: "info", desc: "Riego programado completado en Sector Sur (15 min)." },
        { time: "Ayer 14:15:00", ghId: 1, type: "Clima",      severity: "info", desc: "Despliegue automático de mallas de sombreo (Tª > 28 °C)." },
        { time: "Ayer 06:18:00", ghId: 3, type: "Pre-alerta", severity: "warn", desc: "Pre-alerta térmica en Invernadero 3 (11.5 °C). Calefacción arrancó en automático y recuperó a las 06:34." }
    ]

    function buildDefaultGreenhouses() {
        return [
            {
                id: 1, code: "INV-01", name: "Invernadero 1", crop: "Tomate",
                temp: 22.4, trend: "estable", tempValid: true, lastValidTemp: 22.4, lastValidTime: "07:45",
                humidity: 64, radiation: 410, pumpFault: false, waterCut: false,
                sectors: [
                    { id: "Norte", soilHumidity: 67, lastIrrigation: "07:00", valveOpen: false, programPaused: false,
                      cycles: [{ id: "c1n1", start: "07:00", duration: 15, days: "L-M-X-J-V-S-D", maxHum: 70 }] },
                    { id: "Sur", soilHumidity: 54, lastIrrigation: "07:20", valveOpen: false, programPaused: false,
                      cycles: [{ id: "c1s1", start: "07:20", duration: 15, days: "L-M-X-J-V-S-D", maxHum: 68 }] }
                ],
                actuators: {
                    calefaccion: { label: "Calefacción",        shortName: "Calef.",   mode: "auto", on: false, onText: "Encendida",   offText: "Apagada",   onVerb: "Encender",  offVerb: "Apagar" },
                    ventanas:    { label: "Ventanas cenitales", shortName: "Ventanas", mode: "auto", on: false, onText: "Abiertas",    offText: "Cerradas",  onVerb: "Abrir",     offVerb: "Cerrar" },
                    mallas:      { label: "Mallas de sombreo",  shortName: "Mallas",   mode: "auto", on: false, onText: "Desplegadas", offText: "Recogidas", onVerb: "Desplegar", offVerb: "Recoger" },
                    bomba:       { label: "Bomba de riego",     shortName: "Bomba",    mode: "auto", on: false, onText: "En marcha",   offText: "Parada",    onVerb: "Arrancar",  offVerb: "Parar" }
                },
                setpoints: { minHeat: 10, preMargin: 2, ventOpen: 26, shadeRad: 780, maxHum: 82 }
            },
            {
                id: 2, code: "INV-02", name: "Invernadero 2", crop: "Tomate",
                temp: 21.8, trend: "estable", tempValid: true, lastValidTemp: 21.8, lastValidTime: "07:45",
                humidity: 66, radiation: 405, pumpFault: false, waterCut: false,
                sectors: [
                    { id: "Norte", soilHumidity: 69, lastIrrigation: "07:40", valveOpen: false, programPaused: false,
                      cycles: [{ id: "c2n1", start: "07:40", duration: 15, days: "L-M-X-J-V-S-D", maxHum: 70 }] },
                    { id: "Sur", soilHumidity: 61, lastIrrigation: "08:00", valveOpen: false, programPaused: false,
                      cycles: [{ id: "c2s1", start: "08:00", duration: 15, days: "L-M-X-J-V-S-D", maxHum: 68 }] }
                ],
                actuators: {
                    calefaccion: { label: "Calefacción",        shortName: "Calef.",   mode: "auto", on: false, onText: "Encendida",   offText: "Apagada",   onVerb: "Encender",  offVerb: "Apagar" },
                    ventanas:    { label: "Ventanas cenitales", shortName: "Ventanas", mode: "auto", on: false, onText: "Abiertas",    offText: "Cerradas",  onVerb: "Abrir",     offVerb: "Cerrar" },
                    mallas:      { label: "Mallas de sombreo",  shortName: "Mallas",   mode: "auto", on: false, onText: "Desplegadas", offText: "Recogidas", onVerb: "Desplegar", offVerb: "Recoger" },
                    bomba:       { label: "Bomba de riego",     shortName: "Bomba",    mode: "auto", on: false, onText: "En marcha",   offText: "Parada",    onVerb: "Arrancar",  offVerb: "Parar" }
                },
                setpoints: { minHeat: 10, preMargin: 2, ventOpen: 26, shadeRad: 760, maxHum: 82 }
            },
            {
                id: 3, code: "INV-03", name: "Invernadero 3", crop: "Pimiento",
                temp: 18.5, trend: "estable", tempValid: true, lastValidTemp: 18.5, lastValidTime: "07:45",
                humidity: 68, radiation: 395, pumpFault: false, waterCut: false,
                sectors: [
                    { id: "Norte", soilHumidity: 71, lastIrrigation: "08:20", valveOpen: false, programPaused: false,
                      cycles: [{ id: "c3n1", start: "08:20", duration: 15, days: "L-M-X-J-V-S-D", maxHum: 72 }] },
                    { id: "Sur", soilHumidity: 65, lastIrrigation: "08:40", valveOpen: false, programPaused: false,
                      cycles: [{ id: "c3s1", start: "08:40", duration: 15, days: "L-M-X-J-V-S-D", maxHum: 72 }] }
                ],
                actuators: {
                    calefaccion: { label: "Calefacción",        shortName: "Calef.",   mode: "auto", on: false, onText: "Encendida",   offText: "Apagada",   onVerb: "Encender",  offVerb: "Apagar" },
                    ventanas:    { label: "Ventanas cenitales", shortName: "Ventanas", mode: "auto", on: false, onText: "Abiertas",    offText: "Cerradas",  onVerb: "Abrir",     offVerb: "Cerrar" },
                    mallas:      { label: "Mallas de sombreo",  shortName: "Mallas",   mode: "auto", on: false, onText: "Desplegadas", offText: "Recogidas", onVerb: "Desplegar", offVerb: "Recoger" },
                    bomba:       { label: "Bomba de riego",     shortName: "Bomba",    mode: "auto", on: false, onText: "En marcha",   offText: "Parada",    onVerb: "Arrancar",  offVerb: "Parar" }
                },
                setpoints: { minHeat: 12, preMargin: 2, ventOpen: 28, shadeRad: 750, maxHum: 78 }
            }
        ]
    }

    property var greenhouses: buildDefaultGreenhouses()
    property int revision: 0

    // Señales hacia Main.qml
    signal toastRequested(string message)
    signal confirmRequested(string title, string message, string summary, string confirmLabel, string confirmTone, var callback)

    function commitGreenhouses(list) {
        greenhouses = JSON.parse(JSON.stringify(list))
        recalcManualCount()
        revision = revision + 1
    }

    function recalcManualCount() {
        var count = 0
        var firstId = 1
        var keys = ["calefaccion", "ventanas", "mallas", "bomba"]
        for (var i = 0; i < greenhouses.length; ++i) {
            var g = greenhouses[i]
            for (var k = 0; k < keys.length; ++k) {
                if (g.actuators[keys[k]].mode === "manual") {
                    if (count === 0) firstId = g.id
                    count++
                }
            }
        }
        manualActuatorCount = count
        firstManualGhId = firstId
    }

    function getGh(id) {
        for (var i = 0; i < greenhouses.length; ++i) {
            if (greenhouses[i].id === id) return greenhouses[i]
        }
        return greenhouses[0]
    }

    function getGhStatus(gh) {
        if (!gh) return { variant: "ok", text: "Correcto" }
        var hasCrit = false
        var hasSensor = !gh.tempValid
        var hasWarn = false
        for (var i = 0; i < activeAlarms.length; ++i) {
            var a = activeAlarms[i]
            if (a.ghId === gh.id) {
                if (a.severity === "crit") hasCrit = true
                else if (a.severity === "sensor") hasSensor = true
                else if (a.severity === "warn") hasWarn = true
            }
        }
        if (hasCrit) return { variant: "crit", text: "Alarma" }
        if (hasSensor) return { variant: "sensor", text: "Sin datos" }
        if (hasWarn) return { variant: "warn", text: "Atención" }
        return { variant: "ok", text: "Correcto" }
    }

    function isClimateManual(gh) {
        if (!gh) return false
        return gh.actuators.calefaccion.mode === "manual"
            || gh.actuators.ventanas.mode === "manual"
            || gh.actuators.mallas.mode === "manual"
    }

    function isAnyManual(gh) {
        if (!gh) return false
        return isClimateManual(gh) || gh.actuators.bomba.mode === "manual"
    }

    function lastIrrigationOf(gh) {
        if (!gh || !gh.sectors || gh.sectors.length < 2) return "--:--"
        return gh.sectors[0].lastIrrigation > gh.sectors[1].lastIrrigation
               ? gh.sectors[0].lastIrrigation
               : gh.sectors[1].lastIrrigation
    }

    function avgSoilHumidity() {
        var total = 0
        var n = 0
        for (var i = 0; i < greenhouses.length; ++i) {
            var secs = greenhouses[i].sectors
            for (var j = 0; j < secs.length; ++j) {
                total += secs[j].soilHumidity
                n++
            }
        }
        return n > 0 ? Math.round(total / n) : 0
    }

    function totalCyclesCount() {
        var total = 0
        for (var i = 0; i < greenhouses.length; ++i) {
            var secs = greenhouses[i].sectors
            for (var j = 0; j < secs.length; ++j) {
                total += secs[j].cycles.length
            }
        }
        return total
    }

    function setPlatform(plat) {
        platform = plat
        if (plat === "caseta" && currentView === "c04") {
            currentView = "c01"
        }
    }

    function navigate(viewName, ghId) {
        if (ghId !== undefined && ghId > 0) {
            selectedGhId = ghId
        }
        currentView = viewName
    }

    function appendLog(ghId, type, severity, desc) {
        var next = auditLog.slice()
        next.unshift({ time: "Ahora", ghId: ghId, type: type, severity: severity, desc: desc })
        auditLog = next
    }

    function setClimateMode(ghId, mode) {
        var list = greenhouses.slice()
        var g = null
        for (var i = 0; i < list.length; ++i) {
            if (list[i].id === ghId) { g = list[i]; break }
        }
        if (!g) return
        var keys = ["calefaccion", "ventanas", "mallas"]
        for (var k = 0; k < keys.length; ++k) {
            g.actuators[keys[k]].mode = mode
            if (mode === "auto" && !(g.id === 3 && faultHelada)) {
                g.actuators[keys[k]].on = false
            }
        }
        commitGreenhouses(list)
        appendLog(ghId, "Modo", "info", "Clima de " + g.name + " en modo " + (mode === "manual" ? "MANUAL" : "AUTOMÁTICO") + ".")
        toastRequested(g.name + ": clima en modo " + (mode === "manual" ? "Manual" : "Automático"))
    }

    function requestActuatorMode(ghId, actKey, targetMode) {
        var g = getGh(ghId)
        if (!g || g.actuators[actKey].mode === targetMode) return
        var act = g.actuators[actKey]
        var exec = function() {
            var list = greenhouses.slice()
            var target = getGh(ghId)
            target.actuators[actKey].mode = targetMode
            commitGreenhouses(list)
            appendLog(ghId, "Modo", "info", act.label + " en modo " + (targetMode === "manual" ? "MANUAL" : "AUTOMÁTICO") + ".")
            toastRequested(act.label + ": modo " + (targetMode === "manual" ? "Manual" : "Automático"))
        }
        if (!isCaseta) {
            confirmRequested(
                "Confirmación de cambio remoto",
                "Va a cambiar " + act.label + " de " + g.name + " (" + g.crop + ") a modo " + (targetMode === "manual" ? "Manual" : "Automático") + ".",
                "Compruebe que no hay operarios trabajando dentro del invernadero antes de confirmar.",
                "Confirmar cambio",
                "warn",
                exec
            )
        } else {
            exec()
        }
    }

    function requestActuatorToggle(ghId, actKey) {
        var g = getGh(ghId)
        if (!g) return
        var act = g.actuators[actKey]
        if (actKey === "bomba" && g.pumpFault && !act.on) {
            toastRequested("No se puede arrancar: bomba averiada")
            return
        }
        var nextOn = !act.on
        var actionText = nextOn ? act.onText : act.offText
        var verb = nextOn ? act.onVerb : act.offVerb
        var exec = function() {
            var list = greenhouses.slice()
            var target = getGh(ghId)
            target.actuators[actKey].mode = "manual"
            target.actuators[actKey].on = nextOn
            if (ghId === 3 && actKey === "calefaccion" && nextOn && faultHelada) {
                target.temp = 10.6
                target.trend = "subiendo"
                faultHelada = false
                resolveAlarm("helada_gh3", "Calefacción activada manualmente (10.6 °C)")
            }
            commitGreenhouses(list)
            appendLog(ghId, "Manual", "info", act.label + " -> " + actionText + " en modo MANUAL.")
            toastRequested(act.label + " (" + g.name + "): " + actionText)
        }
        if (!isCaseta) {
            confirmRequested(
                "Confirmación de accionamiento remoto",
                "Va a " + verb.toLowerCase() + " " + act.label + " en " + g.name + " (" + g.crop + ") de forma remota.",
                "El equipo quedará en modo Manual. Verifique que no hay personal en riesgo dentro del recinto.",
                verb,
                "crit",
                exec
            )
        } else {
            exec()
        }
    }

    function setPumpHOA(ghId, choice) {
        var g = getGh(ghId)
        if (!g) return
        if (choice === "on" && g.pumpFault) {
            toastRequested("No se puede poner en marcha: bomba averiada")
            return
        }
        var exec = function() {
            var list = greenhouses.slice()
            var target = getGh(ghId)
            var bomba = target.actuators.bomba
            if (choice === "off") {
                bomba.mode = "manual"
                bomba.on = false
                for (var s = 0; s < target.sectors.length; ++s) target.sectors[s].valveOpen = false
                appendLog(ghId, "Bomba", "info", "Bomba de riego parada manualmente en " + target.name + ".")
                toastRequested(target.name + ": bomba parada")
            } else if (choice === "auto") {
                bomba.mode = "auto"
                bomba.on = target.sectors[0].valveOpen || target.sectors[1].valveOpen
                appendLog(ghId, "Bomba", "info", "Bomba de riego en modo Automático en " + target.name + ".")
                toastRequested(target.name + ": bomba en automático")
            } else if (choice === "on") {
                bomba.mode = "manual"
                bomba.on = true
                appendLog(ghId, "Bomba", "info", "Bomba de riego puesta en marcha manualmente en " + target.name + ".")
                toastRequested(target.name + ": bomba en marcha (manual)")
            }
            commitGreenhouses(list)
        }
        if (!isCaseta) {
            var label = choice === "off" ? "Parada manual" : (choice === "on" ? "En marcha (manual)" : "Automático")
            confirmRequested(
                "Confirmación remota de bomba de riego",
                "Va a cambiar la Bomba de riego de " + g.name + " (" + g.crop + ") a " + label + ".",
                "Compruebe que la maniobra remota sobre el sistema de riego es segura antes de confirmar.",
                "Confirmar: " + label,
                choice === "off" ? "crit" : (choice === "on" ? "warn" : "primary"),
                exec
            )
        } else {
            exec()
        }
    }

    function forceQuickIrrigation(ghId, sectorId) {
        var g = getGh(ghId)
        if (!g) return
        var sec = null
        for (var i = 0; i < g.sectors.length; ++i) {
            if (g.sectors[i].id === sectorId) { sec = g.sectors[i]; break }
        }
        if (!sec) return
        if (g.pumpFault || g.waterCut) {
            toastRequested("Riego bloqueado: revise la bomba o el suministro de agua")
            return
        }
        if (!sec.valveOpen && g.actuators.bomba.mode === "manual" && !g.actuators.bomba.on) {
            toastRequested("Bomba bloqueada en Parada — pásela a Automático para regar")
            return
        }
        var nextOpen = !sec.valveOpen
        var exec = function() {
            var list = greenhouses.slice()
            var target = getGh(ghId)
            var tSec = target.sectors[0].id === sectorId ? target.sectors[0] : target.sectors[1]
            tSec.valveOpen = nextOpen
            target.actuators.bomba.on = target.sectors[0].valveOpen || target.sectors[1].valveOpen
            if (nextOpen) {
                tSec.lastIrrigation = clockText
                tSec.soilHumidity = Math.min(82, tSec.soilHumidity + 4)
                appendLog(ghId, "Riego", "info", "Riego puntual activado en Sector " + tSec.id + ".")
                toastRequested("Regando " + target.name + " · Sector " + tSec.id)
            } else {
                appendLog(ghId, "Riego", "info", "Riego detenido en Sector " + tSec.id + ".")
                toastRequested("Riego detenido en Sector " + tSec.id)
            }
            commitGreenhouses(list)
        }
        if (!isCaseta) {
            confirmRequested(
                "Confirmación de riego remoto",
                (nextOpen ? "Va a activar un riego puntual" : "Va a parar el riego") + " en " + g.name + " · Sector " + sec.id + ".",
                "",
                nextOpen ? "Regar ahora" : "Parar riego",
                nextOpen ? "ok" : "crit",
                exec
            )
        } else {
            exec()
        }
    }

    function togglePauseSectorProgram(ghId, sectorId) {
        var list = greenhouses.slice()
        var target = getGh(ghId)
        var tSec = target.sectors[0].id === sectorId ? target.sectors[0] : target.sectors[1]
        tSec.programPaused = !tSec.programPaused
        commitGreenhouses(list)
        appendLog(ghId, "Programa", "info", "Programa del Sector " + tSec.id + " " + (tSec.programPaused ? "PAUSADO" : "ACTIVO") + ".")
        toastRequested("Sector " + tSec.id + ": programa " + (tSec.programPaused ? "pausado" : "activo"))
    }

    function toggleDemoFault(key) {
        var list = greenhouses.slice()
        var gh1 = list[0], gh2 = list[1], gh3 = list[2]

        if (key === "prealerta") {
            faultPreAlerta = !faultPreAlerta
            if (faultPreAlerta) {
                faultHelada = false
                exteriorTemp = 3.5
                gh3.temp = 11.2
                gh3.trend = "bajando"
                upsertAlarm("prealerta_gh3", 3, "warn", "AVISO DE FRÍO",
                            "11.2 °C y bajando",
                            "Temperatura cerca del límite mínimo del pimiento (10 °C).",
                            "prealerta_activa")
            } else {
                resolveAlarm("prealerta_gh3", "Temperatura estabilizada")
                if (!faultHelada) {
                    exteriorTemp = 14.2
                    gh3.temp = 18.5
                    gh3.trend = "estable"
                }
            }
        } else if (key === "helada") {
            faultHelada = !faultHelada
            if (faultHelada) {
                faultPreAlerta = false
                exteriorTemp = -2.0
                gh3.temp = 7.0
                gh3.trend = "bajando"
                gh3.actuators.calefaccion.mode = "auto"
                gh3.actuators.calefaccion.on = false
                resolveAlarm("prealerta_gh3", "Escalada a helada")
                upsertAlarm("helada_gh3", 3, "crit", "HELADA",
                            "7.0 °C y bajando",
                            "Calefacción apagada pese a estar en automático. Ventanas cerradas.",
                            "activa_no_reconocida")
            } else {
                exteriorTemp = 14.2
                gh3.temp = 16.5
                gh3.trend = "estable"
                resolveAlarm("helada_gh3", "Temperatura recuperada (> 10 °C)")
            }
        } else if (key === "bomba") {
            faultBomba = !faultBomba
            gh1.pumpFault = faultBomba
            if (faultBomba) {
                gh1.actuators.bomba.on = false
                upsertAlarm("bomba_gh1", 1, "crit", "BOMBA AVERIADA",
                            "Riego detenido",
                            "La bomba de riego no impulsa agua. Pare el riego o aísle los sectores.",
                            "activa_no_reconocida")
            } else {
                resolveAlarm("bomba_gh1", "Bomba restablecida")
            }
        } else if (key === "corteAgua") {
            faultCorteAgua = !faultCorteAgua
            gh1.waterCut = faultCorteAgua
            if (faultCorteAgua) {
                upsertAlarm("agua_gh1", 1, "crit", "CORTE DE AGUA",
                            "Sin caudal · Sector Sur",
                            "No entra agua durante el riego. Pare la bomba para evitar averías.",
                            "activa_no_reconocida")
            } else {
                resolveAlarm("agua_gh1", "Suministro restablecido")
            }
        } else if (key === "sensor") {
            faultSensorSinDatos = !faultSensorSinDatos
            gh2.tempValid = !faultSensorSinDatos
            if (faultSensorSinDatos) {
                upsertAlarm("sensor_gh2", 2, "sensor", "SENSOR SIN DATOS",
                            "Última lectura: 21.8 °C (07:45)",
                            "El medidor de temperatura no responde. No se muestra 0 °C ni se dispara helada.",
                            "activa_no_reconocida")
            } else {
                resolveAlarm("sensor_gh2", "Comunicación restablecida")
            }
        }
        commitGreenhouses(list)
    }

    function resetDemo() {
        faultPreAlerta = false
        faultHelada = false
        faultBomba = false
        faultCorteAgua = false
        faultSensorSinDatos = false
        exteriorTemp = 14.2
        activeAlarms = []
        commitGreenhouses(buildDefaultGreenhouses())
        toastRequested("Prototipo restablecido a operación normal")
    }

    function upsertAlarm(code, ghId, severity, title, valueText, detail, initialState) {
        var list = activeAlarms.slice()
        for (var i = 0; i < list.length; ++i) {
            if (list[i].code === code) {
                list[i].valueText = valueText
                list[i].detail = detail
                list[i].state = initialState
                activeAlarms = sortAlarms(list)
                return
            }
        }
        var ghName = "Invernadero " + ghId + (ghId === 3 ? " (Pimiento)" : " (Tomate)")
        list.unshift({
            code: code,
            ghId: ghId,
            ghName: ghName,
            severity: severity,
            title: title,
            valueText: valueText,
            detail: detail,
            state: initialState,
            startTime: "06:30:12",
            ackTime: ""
        })
        activeAlarms = sortAlarms(list)
        appendLog(ghId, "Alarma", severity, "[INICIO] " + title + " — " + ghName + " (" + valueText + ")")
    }

    function resolveAlarm(code, reason) {
        var list = activeAlarms.slice()
        var next = []
        for (var i = 0; i < list.length; ++i) {
            var a = list[i]
            if (a.code === code) {
                if (a.state === "activa_no_reconocida") {
                    a.state = "resuelta_no_reconocida"
                    next.push(a)
                    appendLog(a.ghId, "Alarma", "info", "[NORMALIZADA SIN ACUSE] " + a.title + " — " + reason)
                } else {
                    appendLog(a.ghId, "Alarma", "info", "[RESUELTA] " + a.title + " — " + reason)
                }
            } else {
                next.push(a)
            }
        }
        activeAlarms = sortAlarms(next)
    }

    function acknowledgeAlarm(code) {
        var list = activeAlarms.slice()
        var next = []
        for (var i = 0; i < list.length; ++i) {
            var a = list[i]
            if (a.code === code) {
                if (a.state === "resuelta_no_reconocida") {
                    appendLog(a.ghId, "Alarma", "info", "[REVISADA] " + a.title + " (" + a.ghName + ")")
                    toastRequested("Incidencia revisada y archivada en el histórico")
                } else {
                    a.state = "activa_reconocida"
                    a.ackTime = "06:31:05"
                    next.push(a)
                    appendLog(a.ghId, "Acuse", "info", "Alarma reconocida (sonido silenciado): " + a.title)
                    toastRequested("Sonido silenciado — el aviso sigue visible hasta resolverse")
                }
            } else {
                next.push(a)
            }
        }
        activeAlarms = sortAlarms(next)
    }

    function jumpToAlarmControl(alarm) {
        if (!alarm) return
        selectedGhId = alarm.ghId
        focusGhId = alarm.ghId
        var isIrr = alarm.code.indexOf("bomba") === 0 || alarm.code.indexOf("agua") === 0
        if (isCaseta && isIrr) {
            navigate("c05", alarm.ghId)
        } else {
            detailSubTab = "actuators"
            navigate("c02", alarm.ghId)
        }
        toastRequested("Acceso directo a Invernadero " + alarm.ghId)
    }

    function sortAlarms(list) {
        var sevRank = { "crit": 1, "sensor": 2, "warn": 3 }
        var stRank = { "activa_no_reconocida": 1, "prealerta_activa": 2, "activa_reconocida": 3, "resuelta_no_reconocida": 4 }
        return list.sort(function(a, b) {
            var sa = sevRank[a.severity] || 9
            var sb = sevRank[b.severity] || 9
            if (sa !== sb) return sa - sb
            return (stRank[a.state] || 9) - (stRank[b.state] || 9)
        })
    }

    function filteredAuditLog() {
        var out = []
        for (var i = 0; i < auditLog.length; ++i) {
            var ev = auditLog[i]
            if (auditFilter === "all") {
                out.push(ev)
            } else if (auditFilter === "alarms") {
                if (ev.type === "Alarma" || ev.type === "Pre-alerta" || ev.type === "Acuse") out.push(ev)
            } else if (String(ev.ghId) === auditFilter) {
                out.push(ev)
            }
        }
        return out
    }

    function logsForGh(ghId) {
        var out = []
        for (var i = 0; i < auditLog.length; ++i) {
            if (auditLog[i].ghId === ghId) out.push(auditLog[i])
        }
        return out
    }

    function buildSeriesData(ghId, range) {
        if (range === "empty") return []
        var points = range === "24h" ? 24 : 28
        var data = []
        for (var i = 0; i < points; ++i) {
            var hour = range === "24h" ? i : (i % 4) * 6
            var hStr = (hour < 10 ? "0" : "") + hour
            var label = range === "24h" ? (hStr + ":00") : ("D" + (Math.floor(i / 4) + 1) + " " + hStr + "h")
            var solar = Math.max(0, Math.sin(((hour - 6) / 14.0) * Math.PI))
            var rad = Math.round(solar * (ghId === 1 ? 860 : 790))
            var tempExt = Number((10 + solar * 14).toFixed(1))
            var tempInt = Number(((ghId === 3 ? 13.5 + solar * 14 : 15 + solar * 15)).toFixed(1))
            var afterIrr = hour >= 7 ? (hour - 7) : (hour + 17)
            var humNorte = Math.max(46, Math.min(74, Math.round(70 - afterIrr * 0.7 - solar * 5)))
            var dropFactor = ghId === 1 ? 1.55 : 0.95
            var humSur = Math.max(32, Math.min(72, Math.round(69 - afterIrr * dropFactor - solar * (ghId === 1 ? 12 : 6))))
            data.push({ label: label, humNorte: humNorte, humSur: humSur, radiacion: rad, tempInt: tempInt, tempExt: tempExt })
        }
        return data
    }

    function timeToMin(hhmm) {
        if (!hhmm || hhmm.indexOf(":") < 0) return -1
        var parts = hhmm.split(":")
        if (parts.length !== 2) return -1
        var h = Number(parts[0])
        var m = Number(parts[1])
        if (isNaN(h) || isNaN(m) || h < 0 || h > 23 || m < 0 || m > 59) return -1
        return h * 60 + m
    }

    function findOverlap(startStr, duration, excludeCycleId) {
        var s1 = timeToMin(startStr)
        var e1 = s1 + duration
        for (var i = 0; i < greenhouses.length; ++i) {
            var g = greenhouses[i]
            for (var j = 0; j < g.sectors.length; ++j) {
                var sec = g.sectors[j]
                for (var c = 0; c < sec.cycles.length; ++c) {
                    var cy = sec.cycles[c]
                    if (cy.id === excludeCycleId) continue
                    var s2 = timeToMin(cy.start)
                    var e2 = s2 + cy.duration
                    if (s1 < e2 && s2 < e1) {
                        return { ghName: g.name, sectorId: sec.id, start: cy.start, duration: cy.duration }
                    }
                }
            }
        }
        return null
    }

    function requestAddIrrigationCycle(ghId, sectorId, startStr, duration, maxHum, days) {
        if (timeToMin(startStr) < 0) {
            return { ok: false, message: "Formato de hora inválido. Use HH:MM (ej. 18:30)." }
        }
        if (isNaN(duration) || duration <= 0 || duration > 120) {
            return { ok: false, message: "La duración debe estar entre 1 y 120 minutos." }
        }
        if (isNaN(maxHum) || maxHum < 10 || maxHum > 95) {
            return { ok: false, message: "La humedad condicionante debe estar entre 10 % y 95 %." }
        }
        var conflict = findOverlap(startStr, duration, "")
        if (conflict) {
            return {
                ok: false,
                message: "Solapamiento con " + conflict.ghName + " · Sector " + conflict.sectorId
                         + " (" + conflict.start + ", " + conflict.duration + " min). Modifique la hora para no sobrecargar la bomba."
            }
        }
        var g = getGh(ghId)
        confirmRequested(
            "Confirmar guardado de riego",
            "Se añadirá un ciclo de riego en " + g.name + " (" + g.crop + ") · Sector " + sectorId + ".",
            "Ciclo: " + startStr + " · " + duration + " min · " + days + " · Solo si suelo < " + maxHum + "%.\nSin cambios en el resto de sectores e invernaderos.",
            "Guardar y activar",
            "primary",
            function() {
                var list = greenhouses.slice()
                var target = getGh(ghId)
                var tSec = target.sectors[0].id === sectorId ? target.sectors[0] : target.sectors[1]
                tSec.cycles.push({ id: "cyc-" + Date.now(), start: startStr, duration: duration, days: days, maxHum: maxHum })
                commitGreenhouses(list)
                appendLog(ghId, "Programa", "info", "Nuevo ciclo en Sector " + sectorId + ": " + startStr + " (" + duration + " min, suelo < " + maxHum + "%).")
                toastRequested("Programa guardado — " + target.name + ", Sector " + sectorId)
            }
        )
        return { ok: true, message: "Horario validado sin conflictos." }
    }

    function deleteIrrigationCycle(ghId, sectorId, cycleId) {
        var g = getGh(ghId)
        var sec = g.sectors[0].id === sectorId ? g.sectors[0] : g.sectors[1]
        var cyc = null
        for (var i = 0; i < sec.cycles.length; ++i) {
            if (sec.cycles[i].id === cycleId) { cyc = sec.cycles[i]; break }
        }
        if (!cyc) return
        confirmRequested(
            "Eliminar ciclo de riego",
            "¿Eliminar el riego de las " + cyc.start + " (" + cyc.duration + " min) en " + g.name + " · Sector " + sectorId + "?",
            "",
            "Eliminar",
            "crit",
            function() {
                var list = greenhouses.slice()
                var target = getGh(ghId)
                var tSec = target.sectors[0].id === sectorId ? target.sectors[0] : target.sectors[1]
                var kept = []
                for (var k = 0; k < tSec.cycles.length; ++k) {
                    if (tSec.cycles[k].id !== cycleId) kept.push(tSec.cycles[k])
                }
                tSec.cycles = kept
                commitGreenhouses(list)
                appendLog(ghId, "Programa", "info", "Ciclo eliminado en Sector " + sectorId + " (" + cyc.start + ").")
                toastRequested("Ciclo eliminado")
            }
        )
    }

    function requestSaveClimateSetpoints(ghId, minHeat, preMargin, ventOpen, shadeRad, maxHum) {
        if (isNaN(minHeat) || isNaN(preMargin) || isNaN(ventOpen) || isNaN(shadeRad) || isNaN(maxHum)) {
            return { ok: false, message: "Introduzca valores numéricos válidos en todas las consignas." }
        }
        if (minHeat >= ventOpen) {
            return { ok: false, message: "La temperatura de calefacción debe ser inferior a la de ventilación." }
        }
        if (ventOpen - minHeat < 4) {
            return { ok: false, message: "Mantenga al menos 4 °C de margen entre calefacción y ventilación." }
        }
        if (shadeRad < 300 || shadeRad > 950) {
            return { ok: false, message: "Umbral de radiación fuera de rango (300–950 W/m²)." }
        }
        if (preMargin < 1 || preMargin > 5) {
            return { ok: false, message: "El margen de pre-alerta debe estar entre 1 °C y 5 °C." }
        }
        var g = getGh(ghId)
        confirmRequested(
            "Confirmar cambios climáticos",
            "Se actualizarán las consignas de " + g.name + " (" + g.crop + "). Los demás invernaderos no cambian.",
            "Calefacción mín.: " + g.setpoints.minHeat + " °C -> " + minHeat + " °C\nVentilación: " + g.setpoints.ventOpen + " °C -> " + ventOpen + " °C\nMallas: " + g.setpoints.shadeRad + " -> " + shadeRad + " W/m²",
            "Guardar",
            "primary",
            function() {
                var list = greenhouses.slice()
                var target = getGh(ghId)
                target.setpoints = { minHeat: minHeat, preMargin: preMargin, ventOpen: ventOpen, shadeRad: shadeRad, maxHum: maxHum }
                commitGreenhouses(list)
                appendLog(ghId, "Consigna", "info", "Consignas actualizadas (Calef. " + minHeat + " °C, Vent. " + ventOpen + " °C, Mallas " + shadeRad + " W/m²).")
                toastRequested("Consignas guardadas — " + target.name)
            }
        )
        return { ok: true, message: "Consignas validadas correctamente." }
    }
}
