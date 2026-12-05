import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: root
    property var theme
    property var topProcessesService
    spacing: 6

    RowLayout {
        Layout.fillWidth: true
        Text {
            text: "TOP PROCESSES"
            color: theme.muted
            font.pixelSize: 9
            font.weight: Font.Bold
            font.letterSpacing: 1
        }
        Text {
            text: "5 BUSIEST"
            color: theme.muted
            font.pixelSize: 8
            font.letterSpacing: 0.7
        }
        Rectangle {
            radius: 5
            color: Qt.rgba(theme.accent.r, theme.accent.g, theme.accent.b, 0.14)
            implicitWidth: sortLabel.implicitWidth + 12
            implicitHeight: 20
            Text {
                id: sortLabel
                anchors.centerIn: parent
                text: (topProcessesService ? topProcessesService.sortBy : "cpu").toUpperCase()
                color: theme.accent
                font.pixelSize: 8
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
        spacing: 6
        Text { text: "PID"; Layout.preferredWidth: 42; horizontalAlignment: Text.AlignRight; color: theme.muted; font.pixelSize: 8; font.weight: Font.Bold }
        Text { text: "USER"; Layout.preferredWidth: 68; color: theme.muted; font.pixelSize: 8; font.weight: Font.Bold }
        Text { text: "PROCESS"; Layout.fillWidth: true; color: theme.muted; font.pixelSize: 8; font.weight: Font.Bold }
        Text { text: "CPU"; Layout.preferredWidth: 48; horizontalAlignment: Text.AlignRight; color: theme.muted; font.pixelSize: 8; font.weight: Font.Bold }
        Text { text: "MEM"; Layout.preferredWidth: 48; horizontalAlignment: Text.AlignRight; color: theme.muted; font.pixelSize: 8; font.weight: Font.Bold }
    }

    Repeater {
        model: topProcessesService && topProcessesService.available
            ? topProcessesService.processes : []
        delegate: RowLayout {
            required property var modelData
            Layout.fillWidth: true
            spacing: 6
            Text {
                text: String(modelData.pid)
                Layout.preferredWidth: 42
                horizontalAlignment: Text.AlignRight
                color: theme.muted
                font.pixelSize: 9
                font.family: theme.fontFamily
            }
            Text {
                text: modelData.user
                Layout.preferredWidth: 68
                color: theme.muted
                font.pixelSize: 9
                elide: Text.ElideRight
            }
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
                font.pixelSize: 9
                font.family: theme.fontFamily
            }
            Text {
                text: Number(modelData.memPercent).toFixed(1) + "%"
                Layout.preferredWidth: 48
                horizontalAlignment: Text.AlignRight
                color: theme.foreground
                font.pixelSize: 9
                font.family: theme.fontFamily
            }
        }
    }

    Text {
        visible: !topProcessesService || !topProcessesService.available
        text: "Process information unavailable"
        color: theme.muted
        font.pixelSize: 9
    }
}
