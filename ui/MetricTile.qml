import QtQuick
import QtQuick.Layouts
import "."

Rectangle {
    id: root
    property var theme
    property string label: ""
    property string value: "—"
    property string detail: ""
    property real percent: 0
    property var history: []

    color: theme.surface
    radius: 9
    border.width: 1
    border.color: theme.border
    implicitHeight: 104

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 9
        spacing: 5

        Text {
            text: root.label
            color: theme.muted
            font.pixelSize: 8
            font.weight: Font.Bold
            font.letterSpacing: 0.9
        }
        Text {
            text: root.value
            color: theme.foreground
            font.pixelSize: 20
            font.weight: Font.DemiBold
            font.family: theme.fontFamily
        }
        Text {
            Layout.fillWidth: true
            text: root.detail
            color: theme.muted
            font.pixelSize: 8
            elide: Text.ElideRight
        }
        UsageBar {
            Layout.fillWidth: true
            Layout.preferredHeight: 4
            value: root.percent
            theme: root.theme
        }
        Sparkline {
            Layout.fillWidth: true
            Layout.preferredHeight: 13
            visible: root.history && root.history.length > 1
            points: root.history
            lineColor: theme.accent
        }
    }
}
