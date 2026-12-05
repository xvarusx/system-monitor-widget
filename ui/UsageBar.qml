import QtQuick 2.15

// UsageBar: severity-colored usage bar.
// Receives theme as property. Handles undefined theme gracefully.
Rectangle {
    id: root

    // Injected theme (optional)
    property var theme

    // Value 0-100
    property real value: 0
    property bool vertical: false

    // Fallback theme values
    readonly property int _fallbackSpacingMd: 6
    readonly property int _fallbackRadiusSmall: 4
    readonly property color _fallbackMuted: "#414868"
    readonly property color _fallbackAccent: "#7aa2f7"
    readonly property color _fallbackUrgent: "#f7768e"

    // Resolved theme values (with fallbacks)
    readonly property int t_spacingMd: theme ? theme.spacingMd : _fallbackSpacingMd
    readonly property int t_radiusSmall: theme ? theme.radiusSmall : _fallbackRadiusSmall
    readonly property color t_muted: theme ? theme.muted : _fallbackMuted
    readonly property color t_accent: theme ? theme.accent : _fallbackAccent
    readonly property color t_urgent: theme ? theme.urgent : _fallbackUrgent

    readonly property int heightPx: vertical ? 200 : t_spacingMd
    readonly property int widthPx: vertical ? t_spacingMd : 200

    width: widthPx
    height: heightPx
    radius: t_radiusSmall
    color: Qt.rgba(0, 0, 0, 0)

    // Severity color bound to theme (no hardcoded colors)
    readonly property color barColor: value < 60
        ? t_muted
        : (value <= 85 ? t_accent : t_urgent)

    // Background track
    Rectangle {
        id: track
        anchors.fill: parent
        color: t_muted
        opacity: 0.2
        radius: root.radius
    }

    // Fill bar
    Rectangle {
        id: fill
        color: root.barColor
        radius: root.radius
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        width: vertical ? parent.width : Math.max(parent.width * Math.min(root.value / 100, 1), 1)
        height: vertical ? Math.max(parent.height * Math.min(root.value / 100, 1), 1) : parent.height
    }
}