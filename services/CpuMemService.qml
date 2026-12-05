import QtQuick 2.15
import Quickshell.Io

// CpuMemService: CPU and RAM/swap metrics from /proc/stat and /proc/meminfo.
// File-based, no process spawn (Constitution Principle V).
// Every 2 s cadence. Exposes CpuMemMetric per data-model.md.
Item {
    id: root
    visible: false
    width: 0
    height: 0

    // ---------------------------------------------------------- CpuMemMetric properties
    property real cpuPercent: 0
    property var cpuHistory: []
    property int ramUsed: 0
    property int ramTotal: 0
    property real ramPercent: 0
    property var ramHistory: []
    property int swapUsed: 0
    property int swapTotal: 0
    property real swapPercent: 0
    property bool available: false
    property string error: ""

    // Previous sample for CPU delta calculation
    property int _prevTotal: 0
    property int _prevTotalIdle: 0
    property bool _prevInitialized: false

    // Loading state to prevent overlapping reads (Principle V)
    property bool _statLoading: false
    property bool _meminfoLoading: false
    property bool _statReady: false
    property bool _meminfoReady: false
    property string _statText: ""
    property string _meminfoText: ""

    // ---------------------------------------------------------- FileView sources
    property FileView statFile: FileView {
        path: "/proc/stat"
        watchChanges: false
        printErrors: false
        onLoaded: {
            root._statText = text()
            root._statLoading = false
            root._statReady = true
            root.tryCompute()
        }
        onLoadFailed: {
            root._statLoading = false
            root.available = false
            root.error = "Failed to load /proc/stat"
        }
    }

    property FileView meminfoFile: FileView {
        path: "/proc/meminfo"
        watchChanges: false
        printErrors: false
        onLoaded: {
            root._meminfoText = text()
            root._meminfoLoading = false
            root._meminfoReady = true
            root.tryCompute()
        }
        onLoadFailed: {
            root._meminfoLoading = false
            root.available = false
            root.error = "Failed to load /proc/meminfo"
        }
    }

    // ---------------------------------------------------------- Timer: 2 s cadence
    property Timer refreshTimer: Timer {
        interval: 2000
        repeat: true
        running: true
        onTriggered: root.refresh()
    }

    // ---------------------------------------------------------- Public refresh
    function refresh() {
        if (root._statLoading || root._meminfoLoading) return
        root._statReady = false
        root._meminfoReady = false
        root._statLoading = true
        root._meminfoLoading = true
        root.statFile.path = "/proc/stat"
        root.meminfoFile.path = "/proc/meminfo"
    }

    // ---------------------------------------------------------- Compute when both ready
    function tryCompute() {
        if (!root._statReady || !root._meminfoReady) return
        root.computeMetrics()
        root._statReady = false
        root._meminfoReady = false
    }

    function computeMetrics() {
        root.error = ""
        root.available = true

        // ---- CPU from /proc/stat ----
        var statLines = String(root._statText).split("\n")
        var cpuParts = statLines[0].split(/\s+/)
        var user = Number(cpuParts[1]) || 0
        var nice = Number(cpuParts[2]) || 0
        var system = Number(cpuParts[3]) || 0
        var idle = Number(cpuParts[4]) || 0
        var iowait = Number(cpuParts[5]) || 0
        var irq = Number(cpuParts[6]) || 0
        var softirq = Number(cpuParts[7]) || 0
        var steal = Number(cpuParts[8]) || 0

        var total = user + nice + system + idle + iowait + irq + softirq + steal
        var totalIdle = idle + iowait

        if (root._prevInitialized) {
            var totalDelta = total - root._prevTotal
            var idleDelta = totalIdle - root._prevTotalIdle
            var pct = totalDelta > 0 ? (1 - idleDelta / totalDelta) * 100 : 0
            root.cpuPercent = Math.max(0, Math.min(100, pct))
        } else {
            root.cpuPercent = 0
        }
        root.cpuHistory.push(root.cpuPercent)
        if (root.cpuHistory.length > 60) root.cpuHistory.shift()
        root._prevTotal = total
        root._prevTotalIdle = totalIdle
        root._prevInitialized = true

        // ---- RAM from /proc/meminfo ----
        var memLines = String(root._meminfoText).split("\n")
        var memTotal = 0
        var memAvailable = 0
        var swapTotal = 0
        var swapFree = 0
        for (var i = 0; i < memLines.length; i++) {
            var m = memLines[i].match(/^(MemTotal|MemAvailable|SwapTotal|SwapFree):\s+(\d+)\s*kB/)
            if (m) {
                var kb = Number(m[2])
                if (m[1] === "MemTotal") memTotal = kb * 1024
                if (m[1] === "MemAvailable") memAvailable = kb * 1024
                if (m[1] === "SwapTotal") swapTotal = kb * 1024
                if (m[1] === "SwapFree") swapFree = kb * 1024
            }
        }

        root.ramTotal = memTotal
        root.ramUsed = Math.max(0, memTotal - memAvailable)
        root.ramPercent = memTotal > 0 ? (root.ramUsed / memTotal) * 100 : 0
        root.ramHistory.push(root.ramPercent)
        if (root.ramHistory.length > 60) root.ramHistory.shift()

        root.swapTotal = swapTotal
        root.swapUsed = Math.max(0, swapTotal - swapFree)
        root.swapPercent = swapTotal > 0 ? (root.swapUsed / swapTotal) * 100 : 0
    }

    Component.onCompleted: root.refresh()
}
