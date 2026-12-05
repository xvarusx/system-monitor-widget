import Quickshell
import Quickshell.Io
import QtQuick
import "./theme"
import "./ui"
import "./services"

Scope {
    id: root

    Theme { id: theme }
    Settings { id: settings }

    CpuMemService { id: cpuMemService }
    NetworkService { id: networkService }
    DiskService { id: diskService }
    GpuService { id: gpuService }
    TopProcessesService { id: topProcessesService }

    property bool themeReady: theme.ready

    // A regular toplevel is intentional: layer-shell PanelWindow surfaces are
    // compositor-positioned and cannot participate in Hyprland's normal
    // Super + mouse window-move gesture.
    FloatingWindow {
        id: window

        title: "System Monitor"
        screen: settings.selectedScreen
        flags: Qt.FramelessWindowHint
        width: settings.widgetWidth
        height: settings.widgetHeight
        minimumSize: Qt.size(340, 440)
        color: "transparent"
        visible: settings.selectedScreen !== null && themeReady

        Card {
            anchors.fill: parent
            theme: theme
            cpuMemService: cpuMemService
            networkService: networkService
            diskService: diskService
            gpuService: gpuService
            topProcessesService: topProcessesService
            onRequestMove: window.startSystemMove()
        }

        Keys.onEscapePressed: window.visible = false
    }

    IpcHandler {
        target: "hw-card"
        function show(): void { window.visible = true }
        function hide(): void { window.visible = false }
        function toggle(): void { window.visible = !window.visible }
    }
}
