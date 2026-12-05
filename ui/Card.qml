import QtQuick
import QtQuick.Layouts
import "."

Rectangle {
    id: root

    property var theme
    property var cpuMemService
    property var networkService
    property var diskService
    property var gpuService
    property var topProcessesService

    readonly property color panel: theme.surface
    readonly property color borderColor: theme.border
    readonly property color foreground: theme.foreground
    readonly property color muted: theme.muted
    readonly property color accent: theme.accent

    color: Qt.rgba(theme.background.r, theme.background.g, theme.background.b, 0.94)
    radius: theme.radius + 4
    border.width: 1
    border.color: Qt.rgba(borderColor.r, borderColor.g, borderColor.b, 0.9)
    clip: true

    function bytes(value) {
        if (!isFinite(value) || value < 0) return "—"
        if (value >= 1073741824) return (value / 1073741824).toFixed(1) + " GiB"
        if (value >= 1048576) return (value / 1048576).toFixed(0) + " MiB"
        return (value / 1024).toFixed(0) + " KiB"
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 13
        spacing: 9

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Rectangle {
                width: 28
                height: 28
                radius: 8
                color: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.16)
                Text {
                    anchors.centerIn: parent
                    text: "▥"
                    color: root.accent
                    font.pixelSize: 17
                    font.bold: true
                }
            }

            ColumnLayout {
                spacing: 1
                Text {
                    text: "SYSTEM MONITOR"
                    color: root.foreground
                    font.pixelSize: 12
                    font.weight: Font.Bold
                    font.letterSpacing: 1
                }
                Text {
                    text: "LIVE RESOURCE OVERVIEW"
                    color: root.muted
                    font.pixelSize: 8
                    font.letterSpacing: 0.8
                }
            }

            Item { Layout.fillWidth: true }

            Row {
                spacing: 5
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 6
                    height: 6
                    radius: 3
                    color: root.theme.success
                }
                Text {
                    text: "LIVE"
                    color: root.theme.success
                    font.pixelSize: 9
                    font.weight: Font.Bold
                    font.letterSpacing: 0.6
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: root.borderColor
            opacity: 0.8
        }

        RowLayout {
            Layout.fillWidth: true
            Text {
                text: "RESOURCES"
                color: root.muted
                font.pixelSize: 9
                font.weight: Font.Bold
                font.letterSpacing: 1
            }
            Item { Layout.fillWidth: true }
            Text {
                text: "SYSTEM"
                color: root.muted
                font.pixelSize: 8
                font.letterSpacing: 0.8
            }
        }

        GridLayout {
            Layout.fillWidth: true
            columns: 2
            columnSpacing: 8
            rowSpacing: 8

            MetricTile {
                Layout.fillWidth: true
                label: "CPU"
                value: cpuMemService.available ? cpuMemService.cpuPercent.toFixed(1) + "%" : "—"
                detail: "Processor utilization"
                percent: cpuMemService.available ? cpuMemService.cpuPercent : 0
                history: cpuMemService.cpuHistory
                theme: root.theme
            }
            MetricTile {
                Layout.fillWidth: true
                label: "MEMORY"
                value: cpuMemService.available ? cpuMemService.ramPercent.toFixed(1) + "%" : "—"
                detail: cpuMemService.available
                    ? root.bytes(cpuMemService.ramUsed) + " / " + root.bytes(cpuMemService.ramTotal)
                    : "Telemetry unavailable"
                percent: cpuMemService.available ? cpuMemService.ramPercent : 0
                history: cpuMemService.ramHistory
                theme: root.theme
            }
            MetricTile {
                Layout.fillWidth: true
                label: "GPU"
                value: gpuService.available ? gpuService.utilization.toFixed(0) + "%" : "—"
                detail: gpuService.available
                    ? gpuService.name + " · " + root.bytes(gpuService.vramUsed) + " / " + root.bytes(gpuService.vramTotal)
                    : "NVIDIA telemetry unavailable"
                percent: gpuService.available ? gpuService.utilization : 0
                theme: root.theme
                visible: gpuService.available
            }
            MetricTile {
                Layout.fillWidth: true
                label: "ROOT STORAGE"
                value: diskService.available ? diskService.percent.toFixed(1) + "%" : "—"
                detail: diskService.available
                    ? root.bytes(diskService.used) + " used of " + root.bytes(diskService.total)
                    : "Telemetry unavailable"
                percent: diskService.available ? diskService.percent : 0
                theme: root.theme
            }
        }

        Rectangle {
            Layout.fillWidth: true
            radius: 10
            color: root.panel
            border.width: 1
            border.color: root.borderColor
            implicitHeight: networkColumn.implicitHeight + 18

            ColumnLayout {
                id: networkColumn
                anchors.fill: parent
                anchors.margins: 10
                spacing: 7

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: "NETWORK"
                        color: root.muted
                        font.pixelSize: 9
                        font.weight: Font.Bold
                        font.letterSpacing: 1
                    }
                    Item { Layout.fillWidth: true }
                    Text {
                        text: networkService.available ? networkService.networkInterface : "OFFLINE"
                        color: root.muted
                        font.pixelSize: 9
                        font.family: root.theme.fontFamily
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6
                    Text { text: "↓"; color: root.theme.success; font.pixelSize: 15; font.bold: true }
                    Text {
                        text: networkService.available ? networkService.downloadDisplay : "—"
                        color: root.foreground
                        font.pixelSize: 12
                        font.family: root.theme.fontFamily
                        font.bold: true
                    }
                    Item { Layout.fillWidth: true }
                    Text { text: "↑"; color: root.accent; font.pixelSize: 15; font.bold: true }
                    Text {
                        text: networkService.available ? networkService.uploadDisplay : "—"
                        color: root.foreground
                        font.pixelSize: 12
                        font.family: root.theme.fontFamily
                        font.bold: true
                    }
                }

                Sparkline {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 22
                    points: networkService.downloadHistory
                    lineColor: root.theme.success
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 6

            Text {
                text: "SWAP"
                color: root.muted
                font.pixelSize: 9
                font.weight: Font.Bold
                font.letterSpacing: 0.8
            }
            Item { Layout.fillWidth: true }
            Text {
                text: cpuMemService.available
                    ? root.bytes(cpuMemService.swapUsed) + " / " + root.bytes(cpuMemService.swapTotal)
                      + "  ·  " + cpuMemService.swapPercent.toFixed(0) + "%"
                    : "—"
                color: root.foreground
                font.pixelSize: 9
                font.family: root.theme.fontFamily
            }
            Rectangle {
                visible: gpuService.available
                width: 1
                height: 12
                color: root.borderColor
            }
            Text {
                visible: gpuService.available
                text: gpuService.temperature.toFixed(0) + "°C"
                color: root.foreground
                font.pixelSize: 9
                font.family: root.theme.fontFamily
            }
        }

        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: root.borderColor
            opacity: 0.8
        }

        ProcessList {
            Layout.fillWidth: false
            Layout.fillHeight: true
            Layout.minimumHeight: 180
            Layout.preferredWidth: 350
            Layout.maximumWidth: 360
            Layout.alignment: Qt.AlignLeft
            topProcessesService: root.topProcessesService
            theme: root.theme
        }
    }
}
