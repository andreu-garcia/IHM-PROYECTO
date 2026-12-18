pragma Singleton
import QtQuick

QtObject {
    // Paleta "Tierra & Instrumento" (contraste >= 4.5:1 para luz solar directa)
    readonly property color bg: "#e7e3da"
    readonly property color surface: "#fcfbf8"
    readonly property color surfaceSubtle: "#f2efe7"
    readonly property color surfaceRecessed: "#ebe6dc"
    readonly property color border: "#c9c2b4"
    readonly property color borderSubtle: "#ded8cb"
    readonly property color borderStrong: "#8c8475"

    readonly property color text: "#1c1a17"
    readonly property color textSecondary: "#433f38"
    readonly property color textMuted: "#6e685d"

    readonly property color primary: "#1d4d3a"
    readonly property color primaryHover: "#14382a"
    readonly property color primarySoft: "#e6f0eb"
    readonly property color primaryBorder: "#96bda9"

    readonly property color activeEq: "#125b6e"
    readonly property color activeEqHover: "#0d4554"
    readonly property color activeEqSoft: "#e5f2f5"
    readonly property color activeEqBorder: "#7cb3c2"

    readonly property color ok: "#215e3b"
    readonly property color okBg: "#eaf3ec"
    readonly property color okBorder: "#9bc4aa"

    readonly property color warn: "#9c5a08"
    readonly property color warnBg: "#fcf4df"
    readonly property color warnBorder: "#d49422"

    readonly property color crit: "#a61c22"
    readonly property color critBg: "#fceced"
    readonly property color critBorder: "#d4353c"

    readonly property color sensor: "#5c2a80"
    readonly property color sensorBg: "#f3ebf8"
    readonly property color sensorBorder: "#9768ba"

    readonly property color manual: "#b84a14"
    readonly property color manualBg: "#fdf0e6"
    readonly property color manualBorder: "#dc7642"

    readonly property color consoleBg: "#1e221e"
    readonly property color consoleSurface: "#292e29"
    readonly property color consoleBorder: "#3a403a"
    readonly property color consoleText: "#f3f0e8"
    readonly property color consoleMuted: "#a6a196"
    readonly property color simBarBg: "#111310"

    // Tipografía industrial DIN + Monospace para lecturas numéricas
    readonly property string fontFamily: "Bahnschrift"
    readonly property string monoFamily: "Consolas"

    // Radios mecanizados y dimensiones táctiles (RNF-01: >= 48px en caseta)
    readonly property int radius: 4
    readonly property int radiusSm: 3
    readonly property int touchMin: 48
}
