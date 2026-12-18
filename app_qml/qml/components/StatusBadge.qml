import QtQuick
import QtQuick.Layouts
import "../theme"

Rectangle {
    id: badge
    property string text: "Correcto"
    // "ok" | "warn" | "crit" | "sensor" | "manual" | "neutral"
    property string variant: "neutral"
    property bool showDot: true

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
    radius: 2
    implicitHeight: 24
    implicitWidth: row.implicitWidth + 16

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 5

        Rectangle {
            visible: badge.showDot
            Layout.preferredWidth: 7
            Layout.preferredHeight: 7
            radius: 1
            color: badge.fgColor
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
