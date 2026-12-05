import QtQuick 2.15
import Quickshell.Io

// Root filesystem usage. Byte values use double precision, not 32-bit int.
Item {
    id: root
    visible: false
    width: 0
    height: 0

    property real used: 0
    property real total: 0
    property real availableBytes: 0
    property real percent: 0
    property real readWriteRate: 0
    property bool available: false
    property string error: ""
    property bool _dfLoading: false

    property Process dfProc: Process {
        command: ["df", "-B1", "--output=size,used,avail,pcent", "/"]
        stdout: StdioCollector {
            waitForEnd: true
            onStreamFinished: root.processDfOutput(text)
        }
    }

    property Timer refreshTimer: Timer {
        interval: 5000
        repeat: true
        running: true
        onTriggered: root.refresh()
    }

    function refresh() {
        if (root._dfLoading) return
        root._dfLoading = true
        root.dfProc.running = true
    }

    function processDfOutput(output) {
        root._dfLoading = false
        var lines = String(output).trim().split("\n")
        if (lines.length < 2) {
            root.available = false
            root.error = "No root filesystem data returned by df"
            return
        }

        // --output avoids filesystem names and mount paths containing spaces.
        var parts = lines[1].trim().split(/\s+/)
        var totalBytes = Number(parts[0])
        var usedBytes = Number(parts[1])
        var available = Number(parts[2])
        if (parts.length < 4 || !isFinite(totalBytes) || totalBytes <= 0 ||
                !isFinite(usedBytes) || !isFinite(available)) {
            root.available = false
            root.error = "Could not parse root filesystem usage"
            return
        }

        root.total = totalBytes
        root.used = usedBytes
        root.availableBytes = available
        root.percent = Math.max(0, Math.min(100, usedBytes / totalBytes * 100))
        root.available = true
        root.error = ""
    }

    Component.onCompleted: root.refresh()
}
