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

    color: Qt.darker(theme.background, 1.12)
    radius: 10
    border.width: 1
    border.color: theme.border
    implicitHeight: 116

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 11
        spacing: 6

        Text {
            text: root.label
            color: theme.muted
            font.pixelSize: 10
            font.weight: Font.DemiBold
            font.letterSpacing: 1
        }
        Text {
            text: root.value
            color: theme.foreground
            font.pixelSize: 22
            font.weight: Font.DemiBold
            font.family: theme.fontFamily
        }
        Text {
            Layout.fillWidth: true
            text: root.detail
            color: theme.muted
            font.pixelSize: 9
            elide: Text.ElideRight
        }
        UsageBar {
            Layout.fillWidth: true
            Layout.preferredHeight: 5
            value: root.percent
            theme: root.theme
        }
        Sparkline {
            Layout.fillWidth: true
            Layout.preferredHeight: 16
            visible: root.history && root.history.length > 1
            points: root.history
            lineColor: theme.accent
        }
    }
}
