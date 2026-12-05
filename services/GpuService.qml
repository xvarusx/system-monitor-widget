import QtQuick 2.15
import Quickshell.Io

// NVIDIA GPU telemetry from one long-lived nvidia-smi process.
Item {
    id: root
    visible: false
    width: 0
    height: 0

    property string name: ""
    property real utilization: 0
    // NVIDIA reports MiB; converted to bytes for consistent display units.
    property real vramUsed: 0
    property real vramTotal: 0
    property real vramPercent: 0
    property real temperature: 0
    property bool available: false
    property string error: ""

    property Process gpuProc: Process {
        command: [
            "nvidia-smi",
            "--query-gpu=name,utilization.gpu,memory.used,memory.total,temperature.gpu",
            "--format=csv,noheader,nounits",
            "-lms", "2000"
        ]
        stdout: SplitParser {
            splitMarker: "\n"
            onRead: function(line) { root.processGpuLine(line) }
        }
    }

    function processGpuLine(line) {
        var trimmed = String(line).trim()
        if (!trimmed) return
        var parts = trimmed.split(/\s*,\s*/)
        if (parts.length < 5) return

        var utilization = Number(parts[1])
        var usedMiB = Number(parts[2])
        var totalMiB = Number(parts[3])
        var temperature = Number(parts[4])
        if (!parts[0] || !isFinite(utilization) || !isFinite(usedMiB) ||
                !isFinite(totalMiB) || totalMiB <= 0 || !isFinite(temperature)) {
            root.available = false
            root.error = "NVIDIA telemetry returned unavailable values"
            return
        }

        root.name = parts[0]
        root.utilization = Math.max(0, Math.min(100, utilization))
        root.vramUsed = usedMiB * 1024 * 1024
        root.vramTotal = totalMiB * 1024 * 1024
        root.vramPercent = Math.max(0, Math.min(100, usedMiB / totalMiB * 100))
        root.temperature = temperature
        root.available = true
        root.error = ""
    }

    Component.onCompleted: root.gpuProc.running = true

    property Timer startupCheckTimer: Timer {
        interval: 1500
        repeat: false
        running: true
        onTriggered: {
            if (!root.available && root.error === "")
                root.error = "nvidia-smi unavailable"
        }
    }
}
