import QtQuick 2.15
import Quickshell.Io

// TopProcessesService: top 5 processes via `ps -eo pid,comm,%cpu,%mem --sort=-%cpu`
// every 3 s. Excludes monitor's own process and data-collection commands.
// Sort toggle between CPU and memory. No overlapping runs.
// Exposes ProcessMetric per data-model.md.
Item {
    id: root
    visible: false
    width: 0
    height: 0

    // ---------------------------------------------------------- ProcessMetric properties
    property var processes: []
    property string sortBy: "cpu"
    property bool available: false
    property string error: ""

    // Loading state
    property bool _psLoading: false

    // Excluded process names (monitor's own process and data collectors)
    property var _excludedNames: ["hw-card", "quickshell", "qs", "ps", "df", "nvidia-smi"]

    // ---------------------------------------------------------- Process: ps
    property Process psProc: Process {
        id: psProc
        command: root.sortBy === "cpu"
            ? ["ps", "-eo", "user:16,pid,comm,%cpu,%mem", "--sort=-%cpu"]
            : ["ps", "-eo", "user:16,pid,comm,%cpu,%mem", "--sort=-%mem"]
        stdout: StdioCollector {
            waitForEnd: true
            onStreamFinished: root.processPsOutput(text)
        }
    }

    // ---------------------------------------------------------- Timer: 3 s cadence
    property Timer refreshTimer: Timer {
        interval: 3000
        repeat: true
        running: true
        onTriggered: root.refresh()
    }

    // ---------------------------------------------------------- Public refresh
    function refresh() {
        if (root._psLoading) return
        root._psLoading = true
        root.psProc.running = true
    }

    // ---------------------------------------------------------- Sort toggle
    function toggleSort() {
        root.sortBy = root.sortBy === "cpu" ? "mem" : "cpu"
        root.psProc.command = root.sortBy === "cpu"
            ? ["ps", "-eo", "user:16,pid,comm,%cpu,%mem", "--sort=-%cpu"]
            : ["ps", "-eo", "user:16,pid,comm,%cpu,%mem", "--sort=-%mem"]
        root.refresh()
    }

    // ---------------------------------------------------------- Process output handler
    function processPsOutput(text) {
        root._psLoading = false
        root.error = ""
        root.available = true

        var lines = String(text).split("\n")
        var entries = []
        // Skip header line (USER PID COMMAND %CPU %MEM)
        for (var i = 1; i < lines.length && entries.length < 5; i++) {
            var line = lines[i].trim()
            if (line.length === 0) continue
            var parts = line.split(/\s+/)
            // parts[0]=USER, [1]=PID, [2]=COMMAND, [3]=%CPU, [4]=%MEM
            if (parts.length < 5) continue
            var user = parts[0]
            var pid = Number(parts[1]) || 0
            var name = parts[2]
            var cpuPercent = Number(parts[3]) || 0
            var memPercent = Number(parts[4]) || 0

            // Exclude monitor's own process and data-collection commands
            if (root._isExcluded(name)) continue

            entries.push({
                user: user,
                pid: pid,
                name: name,
                cpuPercent: cpuPercent,
                memPercent: memPercent
            })
        }
        root.processes = entries
    }

    function _isExcluded(name) {
        for (var i = 0; i < root._excludedNames.length; i++) {
            if (name === root._excludedNames[i]) return true
        }
        return false
    }

    Component.onCompleted: root.refresh()
}