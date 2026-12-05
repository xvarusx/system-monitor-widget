import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

// ProcessList: top 5 processes with name, CPU percent, memory percent.
// Receives theme and topProcessesService as properties. Handles undefined gracefully.
Column {
    id: root

    // Injected dependencies (optional)
    property var theme
    property var topProcessesService

    // Fallback theme values
    readonly property int _fallbackSpacingSm: 4
    readonly property string _fallbackFontFamily: "monospace"
    readonly property int _fallbackFontSizeCaption: 10
    readonly property color _fallbackMuted: "#414868"
    readonly property color _fallbackForeground: "#cacccc"

    // Fallback service
    readonly property var _fallbackService: QtObject {
        property string sortBy: "cpu"
        property var processes: []
        function toggleSort() {}
    }

    // Resolved values (with fallbacks)
    readonly property var t_service: topProcessesService ? topProcessesService : _fallbackService
    readonly property int t_spacingSm: theme ? theme.spacingSm : _fallbackSpacingSm
    readonly property string t_fontFamily: theme ? theme.fontFamily : _fallbackFontFamily
    readonly property int t_fontSizeCaption: theme ? theme.fontSizeCaption : _fallbackFontSizeCaption
    readonly property color t_muted: theme ? theme.muted : _fallbackMuted
    readonly property color t_foreground: theme ? theme.foreground : _fallbackForeground

    // Sort mode: "cpu" or "mem"
    property string sortBy: t_service.sortBy
    property bool ascending: false

    width: 300

    // Header row with sort toggle
    Row {
        Layout.fillWidth: true
        spacing: t_spacingSm

        Text {
            text: "PROCESS"
            font.family: t_fontFamily
            font.pixelSize: t_fontSizeCaption
            color: t_muted
            Layout.fillWidth: true
        }
        Text {
            text: "CPU%"
            font.family: t_fontFamily
            font.pixelSize: t_fontSizeCaption
            color: t_muted
            width: 50
            horizontalAlignment: Text.AlignRight
        }
        Text {
            text: "MEM%"
            font.family: t_fontFamily
            font.pixelSize: t_fontSizeCaption
            color: t_muted
            width: 50
            horizontalAlignment: Text.AlignRight
        }
        Button {
            text: sortBy === "cpu" ? "Sort: CPU" : "Sort: MEM"
            onClicked: t_service.toggleSort()
            Layout.fillWidth: true
        }
    }

    // Process entries
    Repeater {
        model: t_service.processes
        delegate: Row {
            Layout.fillWidth: true
            spacing: t_spacingSm

            Text {
                text: model.name.length > 25 ? model.name.slice(0, 22) + "..." : model.name
                font.family: t_fontFamily
                font.pixelSize: theme ? theme.fontSizeBody : 12
                color: t_foreground
                elide: Text.ElideRight
                Layout.fillWidth: true
            }
            Text {
                text: model.cpuPercent.toFixed(1) + "%"
                font.family: t_fontFamily
                font.pixelSize: theme ? theme.fontSizeBody : 12
                color: t_foreground
                width: 50
                horizontalAlignment: Text.AlignRight
            }
            Text {
                text: model.memPercent.toFixed(1) + "%"
                font.family: t_fontFamily
                font.pixelSize: theme ? theme.fontSizeBody : 12
                color: t_foreground
                width: 50
                horizontalAlignment: Text.AlignRight
            }
        }
    }
}