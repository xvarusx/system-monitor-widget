import QtQuick 2.15
import Quickshell.Io

// GpuService: GPU metrics via ONE long-lived `nvidia-smi -lms 2000` process
// parsed with SplitParser. Never respawned per sample (Constitution Principle V).
// If nvidia-smi missing, available=false and never retries (Principle VI).
// Every 2 s cadence (streaming). Exposes GpuMetric per data-model.md.
Item {
    id: root
    visible: false
    width: 0
    height: 0

    // ---------------------------------------------------------- GpuMetric properties
    property string name: ""
    property real utilization: 0
    property int vramUsed: 0
    property int vramTotal: 0
    property real vramPercent: 0
    property int temperature: 0
    property bool available: false
    property string error: ""

    // Loading state
    property bool _gpuLoading: false

    // ---------------------------------------------------------- Process: nvidia-smi streaming
    property Process gpuProc: Process {
        id: gpuProc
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

    // ---------------------------------------------------------- Process output handler
    function processGpuLine(line) {
        var trimmed = String(line).trim()
        if (trimmed.length === 0) return

        var parts = trimmed.split(/\s*,\s*/)
        // parts[0]=name, [1]=utilization.gpu, [2]=memory.used (MiB), [3]=memory.total (MiB), [4]=temperature.gpu (°C)
        if (parts.length < 5) return

        root.name = parts[0]
        root.utilization = Number(parts[1]) || 0
        var vramUsedMiB = Number(parts[2]) || 0
        var vramTotalMiB = Number(parts[3]) || 0
        root.temperature = Number(parts[4]) || 0

        // Convert MiB to bytes
        root.vramUsed = vramUsedMiB * 1024 * 1024
        root.vramTotal = vramTotalMiB * 1024 * 1024
        root.vramPercent = vramTotalMiB > 0 ? (vramUsedMiB / vramTotalMiB) * 100 : 0

        root.available = true
        root.error = ""
    }

    // ---------------------------------------------------------- Process error handling
    Component.onCompleted: {
        // Start the long-lived process
        root.gpuProc.running = true
    }

    // Handle process failure (nvidia-smi missing)
    // Process doesn't have onError in Quickshell, so we check after a delay
    property Timer startupCheckTimer: Timer {
        interval: 1000
        repeat: false
        running: true
        onTriggered: root.checkGpuAvailable()
    }

    function checkGpuAvailable() {
        if (!root.available && root.error === "") {
            root.available = false
            root.error = "nvidia-smi not available — GPU section hidden"
        }
    }
}