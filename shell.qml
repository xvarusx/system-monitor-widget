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

    // A desktop widget belongs on the bottom layer: above the wallpaper,
    // but behind normal application windows and the desktop panel/dock.
    PanelWindow {
        id: window

        screen: settings.selectedScreen
        anchors {
            top: true
            right: true
        }
        margins {
            top: settings.offsetY
            right: settings.offsetX
        }

        width: settings.widgetWidth
        height: settings.widgetHeight
        color: "transparent"
        aboveWindows: false
        focusable: false
        exclusiveZone: 0
        visible: settings.selectedScreen !== null && themeReady

        Card {
            anchors.fill: parent
            theme: theme
            cpuMemService: cpuMemService
            networkService: networkService
            diskService: diskService
            gpuService: gpuService
            topProcessesService: topProcessesService
        }
    }

    IpcHandler {
        target: "hw-card"
        function show(): void { window.visible = true }
        function hide(): void { window.visible = false }
        function toggle(): void { window.visible = !window.visible }
    }
}
