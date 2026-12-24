# AgroControl — Interfaz de Supervisión de Invernaderos

Proyecto de la asignatura **Interfaces Humano Máquina (IHM)**
**Tema A:** Invernadero automatizado

## Estructura del repositorio

- `app_qml/` — Prototipo navegable en **Qt**.
  - `qml/theme/Theme.qml` — Paleta *Tierra & Instrumento* y tipografía.
  - `qml/state/MockState.qml` — Estado navegable de demostración.
  - `qml/components/` — `TopBar.qml`, `StatusBadge.qml`, `ConfirmDialog.qml`.
  - `qml/alarms/` — `AlarmBanner.qml`, `AlarmsView.qml`.
  - `qml/supervision/` — `SupervisionView.qml`, `GreenhouseDetailView.qml`, `GreenhouseCardCaseta.qml`, `GreenhouseCardOficina.qml`, `ManualSwitch.qml`.
  - `qml/trends/` — `TrendsView.qml`, `TrendsChartCanvas.qml`, `SparklineCanvas.qml`.
  - `qml/programming/` — `IrrigationProgrammingView.qml`, `PumpSelectorHOA.qml`, `IrrigationTimeline24h.qml`.

## Compilación y ejecución

### Desde Qt Creator
1. Abrir el archivo `app_qml/AgroControl.pro` con **Qt Creator** (`Archivo -> Abrir archivo o proyecto`).
2. Seleccionar el kit **Desktop Qt 6** instalado en el laboratorio.
3. Pulsar **Configurar proyecto** y **Ejecutar** (`Ctrl+R`).

## Uso del prototipo navegable
- La barra superior discreta `PROTOTIPO` permite alternar en caliente entre **Caseta (`1024×600`)** y **Oficina (`1920×1080`)**.
- Incluye disparadores de prueba (*Pre-alerta*, *Helada*, *Bomba*, *Corte agua*, *Sensor* y *Restablecer*) para verificar el banner persistente, las alarmas simultáneas, el modo manual, el salto contextual y los diálogos de confirmación remota.

## Autores
- Ali Abdelhamid
- Andreu García
- Andreu Martinez
- Manuel Martínez
