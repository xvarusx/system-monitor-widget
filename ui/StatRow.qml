import QtQuick
import QtQuick.Layouts

RowLayout {
    id: root
    property var theme
    property string label: ""
    property string value: ""
    property real barValue: 0
    property bool showBar: true
    spacing: 8

    Text {
        text: root.label
        color: theme.foreground
        font.family: theme.fontFamily
        font.pixelSize: theme.fontSizeBody
        Layout.preferredWidth: 58
        elide: Text.ElideRight
    }
    Text {
        text: root.value
        color: theme.foreground
        font.family: theme.fontFamily
        font.pixelSize: theme.fontSizeBody
        horizontalAlignment: Text.AlignRight
        Layout.preferredWidth: 112
    }
    UsageBar {
        visible: root.showBar
        Layout.fillWidth: true
        Layout.preferredHeight: 6
        value: root.barValue
        theme: root.theme
    }
}
