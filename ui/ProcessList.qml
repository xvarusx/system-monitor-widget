import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: root
    property var theme
    property var topProcessesService
    spacing: 7

    RowLayout {
        Layout.fillWidth: true
        Text {
            text: "TOP PROCESSES"
            color: theme.muted
            font.pixelSize: 10
            font.weight: Font.DemiBold
            font.letterSpacing: 1
        }
        Item { Layout.fillWidth: true }
        Rectangle {
            radius: 6
            color: Qt.rgba(theme.accent.r, theme.accent.g, theme.accent.b, 0.14)
            implicitWidth: sortLabel.implicitWidth + 16
            implicitHeight: 24
            Text {
                id: sortLabel
                anchors.centerIn: parent
                text: "SORT: " + (topProcessesService ? topProcessesService.sortBy.toUpperCase() : "CPU")
                color: theme.accent
                font.pixelSize: 9
                font.weight: Font.Bold
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: if (topProcessesService) topProcessesService.toggleSort()
            }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        Text { text: "PROCESS"; Layout.fillWidth: true; color: theme.muted; font.pixelSize: 9 }
        Text { text: "CPU"; Layout.preferredWidth: 48; horizontalAlignment: Text.AlignRight; color: theme.muted; font.pixelSize: 9 }
        Text { text: "MEM"; Layout.preferredWidth: 48; horizontalAlignment: Text.AlignRight; color: theme.muted; font.pixelSize: 9 }
    }

    Repeater {
        model: topProcessesService && topProcessesService.available
            ? topProcessesService.processes : []
        delegate: RowLayout {
            required property var modelData
            Layout.fillWidth: true
            spacing: 6
            Text {
                text: modelData.name
                Layout.fillWidth: true
                color: theme.foreground
                font.pixelSize: 10
                elide: Text.ElideRight
            }
            Text {
                text: Number(modelData.cpuPercent).toFixed(1) + "%"
                Layout.preferredWidth: 48
                horizontalAlignment: Text.AlignRight
                color: theme.foreground
                font.pixelSize: 10
                font.family: theme.fontFamily
            }
            Text {
                text: Number(modelData.memPercent).toFixed(1) + "%"
                Layout.preferredWidth: 48
                horizontalAlignment: Text.AlignRight
                color: theme.foreground
                font.pixelSize: 10
                font.family: theme.fontFamily
            }
        }
    }

    Text {
        visible: !topProcessesService || !topProcessesService.available
        text: "Process information unavailable"
        color: theme.muted
        font.pixelSize: 10
    }
}
