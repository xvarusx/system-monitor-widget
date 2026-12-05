import QtQuick

Rectangle {
    id: root
    property var theme
    property real value: 0

    implicitWidth: 100
    implicitHeight: 6
    radius: height / 2
    color: Qt.rgba(theme.muted.r, theme.muted.g, theme.muted.b, 0.28)

    readonly property color fillColor: value > 85 ? theme.urgent
        : (value >= 60 ? theme.warning : theme.accent)

    Rectangle {
        width: parent.width * Math.max(0, Math.min(100, root.value)) / 100
        height: parent.height
        radius: parent.radius
        color: root.fillColor
    }
}
