import QtQuick
import QtQuick.Layouts
import "../theme"

// Etiqueta de estado con codificación redundante (color + icono geométrico + texto corto, RNF-02)
Rectangle {
    id: badge
    property string text: "Correcto"
    // "ok" | "warn" | "crit" | "sensor" | "manual" | "neutral"
    property string variant: "neutral"
    property bool showDot: true
    property string iconName: ""

    readonly property string resolvedIcon: {
        if (iconName.length > 0) return iconName
        if (variant === "ok") return "check"
        if (variant === "warn") return "warn"
        if (variant === "crit") return "alert"
        if (variant === "sensor") return "sensor-off"
        if (variant === "manual") return "hand"
        return ""
    }

    readonly property color bgColor: {
        if (variant === "ok") return Theme.okBg
        if (variant === "warn") return Theme.warnBg
        if (variant === "crit") return Theme.critBg
        if (variant === "sensor") return Theme.sensorBg
        if (variant === "manual") return Theme.manualBg
        return Theme.surfaceSubtle
    }
    readonly property color fgColor: {
        if (variant === "ok") return Theme.ok
        if (variant === "warn") return Theme.warn
        if (variant === "crit") return Theme.crit
        if (variant === "sensor") return Theme.sensor
        if (variant === "manual") return Theme.manual
        return Theme.textSecondary
    }
    readonly property color bdColor: {
        if (variant === "ok") return Theme.okBorder
        if (variant === "warn") return Theme.warnBorder
        if (variant === "crit") return Theme.critBorder
        if (variant === "sensor") return Theme.sensorBorder
        if (variant === "manual") return Theme.manualBorder
        return Theme.border
    }

    color: bgColor
    border.color: bdColor
    border.width: 1
    radius: 3
    implicitHeight: 24
    implicitWidth: row.implicitWidth + 14

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 5

        AppIcon {
            visible: badge.showDot && badge.resolvedIcon.length > 0
            name: badge.resolvedIcon
            size: 13
            color: badge.fgColor
            strokeWidth: 2.0
        }

        Text {
            text: badge.text.toUpperCase()
            font.family: Theme.fontFamily
            font.pixelSize: 11
            font.bold: true
            font.letterSpacing: 0.4
            color: badge.fgColor
        }
    }
}
