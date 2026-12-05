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

    readonly property color panel: Qt.darker(theme.background, 1.12)
    readonly property color borderColor: theme.border
    readonly property color foreground: theme.foreground
    readonly property color muted: theme.muted
    readonly property color accent: theme.accent

    color: theme.background
    radius: theme.radius
    border.width: 1
    border.color: borderColor
    clip: true

    function bytes(value) {
        if (!isFinite(value) || value < 0) return "—"
        if (value >= 1073741824) return (value / 1073741824).toFixed(1) + " GiB"
        if (value >= 1048576) return (value / 1048576).toFixed(0) + " MiB"
        return (value / 1024).toFixed(0) + " KiB"
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 12

        RowLayout {
            Layout.fillWidth: true
            spacing: 8
            ColumnLayout {
                spacing: 2
                Text {
                    text: "SYSTEM MONITOR"
                    color: root.foreground
                    font.pixelSize: 15
                    font.weight: Font.DemiBold
                    font.letterSpacing: 1
                }
                Text {
                    text: "Live hardware overview"
                    color: root.muted
                    font.pixelSize: 10
                }
            }
            Item { Layout.fillWidth: true }
            Rectangle {
                radius: 10
                color: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.14)
                implicitWidth: statusLabel.implicitWidth + 16
                implicitHeight: 24
                Text {
                    id: statusLabel
                    anchors.centerIn: parent
                    text: "● LIVE"
                    color: root.accent
                    font.pixelSize: 10
                    font.weight: Font.Bold
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: root.borderColor
            opacity: 0.8
        }

        GridLayout {
            Layout.fillWidth: true
            columns: 2
            columnSpacing: 10
            rowSpacing: 10

            MetricTile {
                Layout.fillWidth: true
                label: "CPU"
                value: cpuMemService.available ? cpuMemService.cpuPercent.toFixed(1) + "%" : "n/a"
                detail: "Processor usage"
                percent: cpuMemService.available ? cpuMemService.cpuPercent : 0
                history: cpuMemService.cpuHistory
                theme: root.theme
            }
            MetricTile {
                Layout.fillWidth: true
                label: "MEMORY"
                value: cpuMemService.available ? cpuMemService.ramPercent.toFixed(1) + "%" : "n/a"
                detail: cpuMemService.available
                    ? root.bytes(cpuMemService.ramUsed) + " / " + root.bytes(cpuMemService.ramTotal)
                    : "Unavailable"
                percent: cpuMemService.available ? cpuMemService.ramPercent : 0
                history: cpuMemService.ramHistory
                theme: root.theme
            }
            MetricTile {
                Layout.fillWidth: true
                label: "GPU"
                value: gpuService.available ? gpuService.utilization.toFixed(0) + "%" : "n/a"
                detail: gpuService.available ? gpuService.name + " · " + root.bytes(gpuService.vramUsed) + " / " + root.bytes(gpuService.vramTotal) : "NVIDIA telemetry unavailable"
                percent: gpuService.available ? gpuService.utilization : 0
                theme: root.theme
                visible: gpuService.available
            }
            MetricTile {
                Layout.fillWidth: true
                label: "ROOT DISK"
                value: diskService.available ? diskService.percent.toFixed(1) + "%" : "n/a"
                detail: diskService.available
                    ? root.bytes(diskService.used) + " / " + root.bytes(diskService.total)
                    : "Unavailable"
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
            implicitHeight: networkColumn.implicitHeight + 20

            ColumnLayout {
                id: networkColumn
                anchors.fill: parent
                anchors.margins: 12
                spacing: 8

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: "NETWORK"
                        color: root.muted
                        font.pixelSize: 10
                        font.weight: Font.DemiBold
                        font.letterSpacing: 1
                    }
                    Item { Layout.fillWidth: true }
                    Text {
                        text: networkService.available ? networkService.networkInterface : "offline"
                        color: root.muted
                        font.pixelSize: 10
                    }
                }
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    Text { text: "↓"; color: root.theme.success; font.pixelSize: 16; font.bold: true }
                    Text {
                        text: networkService.available ? networkService.downloadDisplay : "n/a"
                        color: root.foreground
                        font.pixelSize: 13
                        font.family: theme.fontFamily
                        font.bold: true
                    }
                    Item { Layout.fillWidth: true }
                    Text { text: "↑"; color: root.accent; font.pixelSize: 16; font.bold: true }
                    Text {
                        text: networkService.available ? networkService.uploadDisplay : "n/a"
                        color: root.foreground
                        font.pixelSize: 13
                        font.family: theme.fontFamily
                        font.bold: true
                    }
                }
                Sparkline {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 28
                    points: networkService.downloadHistory
                    lineColor: root.theme.success
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            visible: gpuService.available || cpuMemService.available
            spacing: 8
            Text {
                text: "SWAP"
                color: root.muted
                font.pixelSize: 10
                font.weight: Font.DemiBold
            }
            Item { Layout.fillWidth: true }
            Text {
                text: cpuMemService.available
                    ? root.bytes(cpuMemService.swapUsed) + " / " + root.bytes(cpuMemService.swapTotal)
                      + "  ·  " + cpuMemService.swapPercent.toFixed(0) + "%"
                    : "n/a"
                color: root.foreground
                font.pixelSize: 11
                font.family: theme.fontFamily
            }
            Text {
                visible: gpuService.available
                text: "GPU " + gpuService.temperature.toFixed(0) + "°C"
                color: root.foreground
                font.pixelSize: 11
                font.family: theme.fontFamily
            }
        }

        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: root.borderColor
            opacity: 0.8
        }

        ProcessList {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 120
            topProcessesService: root.topProcessesService
            theme: root.theme
        }
    }
}
