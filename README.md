# AgroControl — Interfaz de Supervisión de Invernaderos (IHM · Grupo 2)

Proyecto de la asignatura **Interfaz Humano-Máquina (IHM)**, Grado en Informática Industrial y Robótica (ETSINF, UPV).
**Tema A:** Invernadero automatizado (3 invernaderos — Tomate y Pimiento — 6 sectores de riego y 2 plataformas: Caseta táctil `1024×600` y Oficina `1920×1080`).

## Estructura del repositorio

- `app_qml/` — Prototipo navegable en **Qt 6 / Qt Quick (QML)** para la Entrega 4 (sin lógica C++ de simulador).
  - `qml/theme/Theme.qml` — Paleta *Tierra & Instrumento* y tipografía.
  - `qml/state/MockState.qml` — Estado navegable de demostración.
  - `qml/components/` — `TopBar.qml` (`C-00`), `StatusBadge.qml`, `ConfirmDialog.qml` (`C-06`).
  - `qml/alarms/` — `AlarmBanner.qml` (`C-00`), `AlarmsView.qml` (`C-03`).
  - `qml/supervision/` — `SupervisionView.qml` (`C-01`), `GreenhouseDetailView.qml` (`C-02`), `GreenhouseCardCaseta.qml`, `GreenhouseCardOficina.qml`, `ManualSwitch.qml`.
  - `qml/trends/` — `TrendsView.qml` (`C-04`), `TrendsChartCanvas.qml`, `SparklineCanvas.qml`.
  - `qml/programming/` — `IrrigationProgrammingView.qml` (`C-05`), `PumpSelectorHOA.qml`, `IrrigationTimeline24h.qml`.

## Compilación y ejecución (Qt 6 / laboratorio UPV)

### Desde Qt Creator
1. Abrir el archivo `app_qml/AgroControl.pro` con **Qt Creator** (`Archivo -> Abrir archivo o proyecto`).
2. Seleccionar el kit **Desktop Qt 6** instalado en el laboratorio.
3. Pulsar **Configurar proyecto** y **Ejecutar** (`Ctrl+R`).

### Desde línea de comandos (qmake)
```bash
mkdir -p app_qml/build && cd app_qml/build
qmake ../AgroControl.pro
make
```

## Uso del prototipo navegable
- La barra superior discreta `PROTOTIPO` permite alternar en caliente entre **Caseta (`1024×600`)** y **Oficina (`1920×1080`)**.
- Incluye disparadores de prueba (*Pre-alerta*, *Helada*, *Bomba*, *Corte agua*, *Sensor* y *Restablecer*) para verificar el banner persistente, las alarmas simultáneas, el modo manual (`RF-15`), el salto contextual (`RF-16`) y los diálogos de confirmación remota (`C-06`).

## Autores (Grupo 2)
- Ali Abdelhamid
- Andreu García
- Andreu Martínez
- Manuel Martínez
