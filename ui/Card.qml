import QtQuick 2.15
import QtQuick.Layouts 1.15
import "."

// Card: root card layout for the System Monitor widget.
// Receives services as properties (music-card pattern).
// Binds background color and cornerRadius to Theme (Constitution Principle I).
Rectangle {
    id: root

    // Injected services
    property var theme
    property var cpuMemService
    property var networkService
    property var diskService
    property var gpuService
    property var topProcessesService

    Component.onCompleted: {
        console.log("Card: theme =", theme)
        console.log("Card: theme.spacingSm =", theme ? theme.spacingSm : "undefined")
    }

    color: theme ? theme.background : "#1a1b26"
    radius: theme ? theme.radius : 8

    Column {
        anchors.fill: parent
        anchors.margins: theme.spacingMd
        spacing: theme.spacingMd

        // ---------- CPU row ----------
        StatRow {
            label: "CPU"
            value: cpuMemService.available ? (cpuMemService.cpuPercent * 10).toFixed(0) / 10 + "%" : "n/a"
            barValue: cpuMemService.available ? cpuMemService.cpuPercent : 0
            theme: theme
            Layout.fillWidth: true
        }
        Sparkline {
            points: cpuMemService.available ? cpuMemService.cpuHistory : []
            lineColor: theme.accent
            Layout.fillWidth: true
            Layout.maximumHeight: 30
        }

        // ---------- RAM row ----------
        StatRow {
            label: "RAM"
            value: cpuMemService.available ? cpuMemService.ramPercent.toFixed(0) + "%" : "n/a"
            barValue: cpuMemService.available ? cpuMemService.ramPercent : 0
            theme: theme
            Layout.fillWidth: true
        }
        Sparkline {
            points: cpuMemService.available ? cpuMemService.ramHistory : []
            lineColor: theme.accent
            Layout.fillWidth: true
            Layout.maximumHeight: 30
        }

        // ---------- Swap row ----------
        StatRow {
            label: "Swap"
            value: cpuMemService.available ? cpuMemService.swapPercent.toFixed(0) + "%" : "n/a"
            barValue: cpuMemService.available ? cpuMemService.swapPercent : 0
            theme: theme
            Layout.fillWidth: true
        }

        // ---------- Network row ----------
        StatRow {
            label: "Net"
            value: networkService.available ? networkService.downloadDisplay : "n/a"
            barValue: 0
            theme: theme
            Layout.fillWidth: true
        }
        Sparkline {
            points: networkService.available ? networkService.downloadHistory : []
            lineColor: theme.accent
            Layout.fillWidth: true
            Layout.maximumHeight: 30
        }

        // ---------- GPU rows (hidden when nvidia-smi unavailable) ----------
        Row {
            visible: gpuService.available
            spacing: theme.spacingSm
            Layout.fillWidth: true

            StatRow {
                label: "GPU"
                value: gpuService.available ? gpuService.utilization.toFixed(0) + "%" : "n/a"
                barValue: gpuService.available ? gpuService.utilization : 0
                theme: theme
                Layout.fillWidth: true
            }
            StatRow {
                label: "VRAM"
                value: gpuService.available ? (gpuService.vramUsed / 1024 / 1024).toFixed(0) + " / " + (gpuService.vramTotal / 1024 / 1024).toFixed(0) + " MB" : "n/a"
                barValue: gpuService.available ? gpuService.vramPercent : 0
                theme: theme
                Layout.fillWidth: true
            }
            StatRow {
                label: "Temp"
                value: gpuService.available ? gpuService.temperature.toFixed(0) + " °C" : "n/a"
                barValue: 0
                theme: theme
                Layout.fillWidth: true
            }
        }

        // ---------- Disk row ----------
        StatRow {
            label: "Disk /"
            value: diskService.available ? (diskService.used / 1024 / 1024 / 1024).toFixed(0) + " / " + (diskService.total / 1024 / 1024 / 1024).toFixed(0) + " GB" : "n/a"
            barValue: diskService.available ? diskService.percent : 0
            theme: theme
            Layout.fillWidth: true
        }

        // ---------- Process list ----------
        ProcessList {
            topProcessesService: topProcessesService
            theme: theme
            Layout.fillWidth: true
        }
    }
}