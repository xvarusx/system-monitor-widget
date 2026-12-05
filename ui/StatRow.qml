import QtQuick 2.15
import QtQuick.Layouts 1.15
import "."

// StatRow: one metric row — label, monospace value, usage bar.
// Receives theme as property. Handles undefined theme gracefully.
RowLayout {
    id: root

    // Injected theme (optional)
    property var theme

    // Label text (e.g. "CPU", "RAM")
    property string label: ""
    // Value text (e.g. "42%")
    property string value: ""
    // Bar value 0-100
    property real barValue: 0
    property bool showBar: true

    // Fallback theme values
    readonly property int _fallbackSpacingSm: 4
    readonly property string _fallbackFontFamily: "monospace"
    readonly property int _fallbackFontSizeBody: 12
    readonly property color _fallbackForeground: "#cacccc"
    readonly property color _fallbackMuted: "#414868"

    // Resolved theme values (with fallbacks)
    readonly property int t_spacingSm: theme ? theme.spacingSm : _fallbackSpacingSm
    readonly property string t_fontFamily: theme ? theme.fontFamily : _fallbackFontFamily
    readonly property int t_fontSizeBody: theme ? theme.fontSizeBody : _fallbackFontSizeBody
    readonly property color t_foreground: theme ? theme.foreground : _fallbackForeground
    readonly property color t_muted: theme ? theme.muted : _fallbackMuted

    spacing: t_spacingSm

    Text {
        id: labelText
        text: root.label
        font.family: t_fontFamily
        font.pixelSize: t_fontSizeBody
        color: t_foreground
        width: 60
        elide: Text.ElideRight
    }

    Text {
        id: valueText
        text: root.value
        font.family: t_fontFamily
        font.pixelSize: t_fontSizeBody
        color: t_foreground
        horizontalAlignment: Text.AlignRight
        width: 80
    }

    UsageBar {
        id: usageBar
        visible: root.showBar
        value: root.barValue
        theme: theme
        Layout.fillWidth: true
        Layout.maximumWidth: 120
    }
}