import Quickshell
import Quickshell.Wayland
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

    // Wait for theme to be ready before showing
    property bool themeReady: theme.ready

    PanelWindow {
        id: window

        screen: settings.selectedScreen

        // Namespace for Hyprland layer-shell identification
        WlrLayershell.namespace: "hw-card"

        // Keep the card above the wallpaper but below normal application windows.
        // WlrLayer.Bottom = layer level 1 (above background level 0, below top level 2)
        WlrLayershell.layer: WlrLayer.Bottom

        // Anchor to the configured corner
        anchors {
            top: settings.corner.startsWith("top-")
            bottom: settings.corner.startsWith("bottom-")
            left: settings.corner.endsWith("-left")
            right: settings.corner.endsWith("-right")
        }

        // Margins from screen edges
        margins {
            top: settings.corner.startsWith("top-") ? settings.offsetY : 0
            bottom: settings.corner.startsWith("bottom-") ? settings.offsetY : 0
            left: settings.corner.endsWith("-left") ? settings.offsetX : 0
            right: settings.corner.endsWith("-right") ? settings.offsetX : 0
        }

        // Card size from settings
        implicitWidth: settings.widgetWidth
        implicitHeight: settings.widgetHeight

        // Transparent background, no exclusive zone, no keyboard focus
        color: "transparent"
        exclusiveZone: 0
        focusable: false

        // Only show when we have a valid screen and theme is ready
        visible: settings.selectedScreen !== null && themeReady

        // Card UI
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

    // Optional IPC handler for external control (show/hide/toggle)
    IpcHandler {
        target: "hw-card"

        function show(): void { window.visible = true }
        function hide(): void { window.visible = false }
        function toggle(): void { window.visible = !window.visible }
    }
}