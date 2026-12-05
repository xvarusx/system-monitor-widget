import QtQuick 2.15
import Quickshell.Io

// DiskService: root filesystem usage via `df -B1 /` every 5 s.
// Process spawn (df) every 5 s — within Principle V (no process > every 2 s).
// No overlapping runs. Exposes DiskMetric per data-model.md.
Item {
    id: root
    visible: false
    width: 0
    height: 0

    // ---------------------------------------------------------- DiskMetric properties
    property int used: 0
    property int total: 0
    property int availableBytes: 0
    property real percent: 0
    property real readWriteRate: 0
    property bool available: false
    property string error: ""

    // Loading state
    property bool _dfLoading: false

    // ---------------------------------------------------------- Process: df -B1 /
    property Process dfProc: Process {
        id: dfProc
        command: ["df", "-B1", "/"]
        stdout: StdioCollector {
            waitForEnd: true
            onStreamFinished: root.processDfOutput(text)
        }
    }

    // ---------------------------------------------------------- Timer: 5 s cadence
    property Timer refreshTimer: Timer {
        interval: 5000
        repeat: true
        running: true
        onTriggered: root.refresh()
    }

    // ---------------------------------------------------------- Public refresh
    function refresh() {
        if (root._dfLoading) return
        root._dfLoading = true
        root.dfProc.running = true
    }

    function processDfOutput(text) {
        root._dfLoading = false
        root.error = ""
        root.available = true

        // Parse: "Filesystem 1B-blocks Used Available Use% Mounted on"
        // Example: "/dev/mapper/root 253893804032 177262678016 74452774912 71% /"
        var lines = String(text).split("\n")
        for (var i = 1; i < lines.length; i++) {
            var line = lines[i].trim()
            if (line.endsWith(" /")) {
                var parts = line.split(/\s+/)
                // parts[0]=filesystem, [1]=total, [2]=used, [3]=available, [4]=use%, [5]=mount
                root.total = Number(parts[1]) || 0
                root.used = Number(parts[2]) || 0
                root.availableBytes = Number(parts[3]) || 0
                root.percent = root.total > 0 ? (root.used / root.total) * 100 : 0
                break
            }
        }
    }

    Component.onCompleted: root.refresh()
}
