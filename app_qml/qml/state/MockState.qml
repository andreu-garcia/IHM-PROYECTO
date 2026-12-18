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

    // Estado de demo para equipos en modo manual (usado por TopBar RF-15)
    property int manualActuatorCount: 0
    property int firstManualGhId: 3

    // Filtro de auditoría en C-03 Oficina: "all" | "alarms" | "1" | "2" | "3"
    property string auditFilter: "all"
    property bool showCasetaHistory: false

    // Lista de alarmas activas y pendientes de revisión
    property var activeAlarms: []

    // Historial auditable de muestra (en Entrega 5 vendrá de SQLite)
    property var auditLog: [
        { time: "Hoy 07:00:00",  ghId: 1, type: "Riego",      severity: "info", desc: "Riego programado completado en Sector Norte (15 min)." },
        { time: "Hoy 07:20:00",  ghId: 1, type: "Riego",      severity: "info", desc: "Riego programado completado en Sector Sur (15 min)." },
        { time: "Ayer 14:15:00", ghId: 1, type: "Clima",      severity: "info", desc: "Despliegue automático de mallas de sombreo (Tª > 28 °C)." },
        { time: "Ayer 06:18:00", ghId: 3, type: "Pre-alerta", severity: "warn", desc: "Pre-alerta térmica en Invernadero 3 (11.5 °C). Calefacción arrancó en automático y recuperó a las 06:34." }
    ]

    // Datos base de los 3 invernaderos
    property var greenhouses: [
        {
            id: 1, code: "INV-01", name: "Invernadero 1", crop: "Tomate",
            temp: 22.4, trend: "estable", tempValid: true, lastValidTemp: 22.4, lastValidTime: "07:45",
            humidity: 64, radiation: 410, soilN: 67, soilS: 54, lastIrrigation: "07:20",
            minHeat: 10, ventOpen: 26, shadeRad: 780, maxHum: 82
        },
        {
            id: 2, code: "INV-02", name: "Invernadero 2", crop: "Tomate",
            temp: 21.8, trend: "estable", tempValid: true, lastValidTemp: 21.8, lastValidTime: "07:45",
            humidity: 66, radiation: 405, soilN: 69, soilS: 61, lastIrrigation: "08:00",
            minHeat: 10, ventOpen: 26, shadeRad: 760, maxHum: 82
        },
        {
            id: 3, code: "INV-03", name: "Invernadero 3", crop: "Pimiento",
            temp: 18.5, trend: "estable", tempValid: true, lastValidTemp: 18.5, lastValidTime: "07:45",
            humidity: 68, radiation: 395, soilN: 71, soilS: 65, lastIrrigation: "08:40",
            minHeat: 12, ventOpen: 28, shadeRad: 750, maxHum: 78
        }
    ]

    // Señal para mostrar avisos breves (toast) en Main.qml
    signal toastRequested(string message)

    function setPlatform(plat) {
        platform = plat
        if (plat === "caseta" && (currentView === "c04" || currentView === "c02")) {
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

    function toggleDemoFault(key) {
        if (key === "prealerta") {
            faultPreAlerta = !faultPreAlerta
            if (faultPreAlerta) {
                faultHelada = false
                exteriorTemp = 3.5
                upsertAlarm("prealerta_gh3", 3, "warn", "AVISO DE FRÍO",
                            "11.2 °C y bajando",
                            "Temperatura cerca del límite mínimo del pimiento (10 °C).",
                            "prealerta_activa")
            } else {
                resolveAlarm("prealerta_gh3", "Temperatura estabilizada")
                if (!faultHelada) exteriorTemp = 14.2
            }
        } else if (key === "helada") {
            faultHelada = !faultHelada
            if (faultHelada) {
                faultPreAlerta = false
                exteriorTemp = -2.0
                resolveAlarm("prealerta_gh3", "Escalada a helada")
                upsertAlarm("helada_gh3", 3, "crit", "HELADA",
                            "7.0 °C y bajando",
                            "Calefacción apagada pese a estar en automático. Ventanas cerradas.",
                            "activa_no_reconocida")
            } else {
                exteriorTemp = 14.2
                resolveAlarm("helada_gh3", "Temperatura recuperada (> 10 °C)")
            }
        } else if (key === "bomba") {
            faultBomba = !faultBomba
            if (faultBomba) {
                upsertAlarm("bomba_gh1", 1, "crit", "BOMBA AVERIADA",
                            "Riego detenido",
                            "La bomba de riego no impulsa agua. Pare el riego o aísle los sectores.",
                            "activa_no_reconocida")
            } else {
                resolveAlarm("bomba_gh1", "Bomba restablecida")
            }
        } else if (key === "corteAgua") {
            faultCorteAgua = !faultCorteAgua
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
            if (faultSensorSinDatos) {
                upsertAlarm("sensor_gh2", 2, "sensor", "SENSOR SIN DATOS",
                            "Última lectura: 21.8 °C (07:45)",
                            "El medidor de temperatura no responde. No se muestra 0 °C ni se dispara helada.",
                            "activa_no_reconocida")
            } else {
                resolveAlarm("sensor_gh2", "Comunicación restablecida")
            }
        }
    }

    function resetDemo() {
        faultPreAlerta = false
        faultHelada = false
        faultBomba = false
        faultCorteAgua = false
        faultSensorSinDatos = false
        exteriorTemp = 14.2
        manualActuatorCount = 0
        activeAlarms = []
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
        var isIrr = alarm.code.indexOf("bomba") === 0 || alarm.code.indexOf("agua") === 0
        if (isCaseta) {
            if (isIrr) {
                navigate("c05", alarm.ghId)
            } else {
                focusGhId = alarm.ghId
                navigate("c01", alarm.ghId)
            }
        } else {
            navigate("c02", alarm.ghId)
        }
        toastRequested("Acceso contextual a Invernadero " + alarm.ghId + " (RF-16)")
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
}
