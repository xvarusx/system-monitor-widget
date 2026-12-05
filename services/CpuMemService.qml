import QtQuick 2.15
import Quickshell.Io

// CPU, RAM and swap metrics from Linux procfs.
Item {
    id: root
    visible: false
    width: 0
    height: 0

    property real cpuPercent: 0
    property var cpuHistory: []
    // Byte counters must be real/double: QML int is signed 32-bit and wraps
    // on ordinary machines with more than 2 GiB of memory.
    property real ramUsed: 0
    property real ramTotal: 0
    property real ramPercent: 0
    property var ramHistory: []
    property real swapUsed: 0
    property real swapTotal: 0
    property real swapPercent: 0
    property bool available: false
    property string error: ""

    // /proc/stat counters also exceed signed 32-bit after sufficient uptime.
    property real _prevTotal: 0
    property real _prevTotalIdle: 0
    property bool _prevInitialized: false

    property bool _statLoading: false
    property bool _meminfoLoading: false
    property bool _statReady: false
    property bool _meminfoReady: false
    property string _statText: ""
    property string _meminfoText: ""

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
            root.error = "Failed to read /proc/stat"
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
            root.error = "Failed to read /proc/meminfo"
        }
    }

    property Timer refreshTimer: Timer {
        interval: 2000
        repeat: true
        running: true
        onTriggered: root.refresh()
    }

    function refresh() {
        if (root._statLoading || root._meminfoLoading) return
        root._statReady = false
        root._meminfoReady = false
        root._statLoading = true
        root._meminfoLoading = true
        root.statFile.reload()
        root.meminfoFile.reload()
    }

    function tryCompute() {
        if (!root._statReady || !root._meminfoReady) return
        root.computeMetrics()
        root._statReady = false
        root._meminfoReady = false
    }

    function computeMetrics() {
        var statLines = String(root._statText).split("\n")
        if (statLines.length === 0 || !/^cpu\s/.test(statLines[0])) {
            root.available = false
            root.error = "Invalid /proc/stat data"
            return
        }

        var cpuParts = statLines[0].trim().split(/\s+/)
        var values = cpuParts.slice(1, 9).map(function(v) { return Number(v) || 0 })
        var total = values.reduce(function(sum, value) { return sum + value }, 0)
        var totalIdle = values[3] + values[4]

        if (root._prevInitialized) {
            var totalDelta = total - root._prevTotal
            var idleDelta = totalIdle - root._prevTotalIdle
            root.cpuPercent = totalDelta > 0
                ? Math.max(0, Math.min(100, (1 - idleDelta / totalDelta) * 100))
                : 0
        } else {
            root.cpuPercent = 0
        }
        root.cpuHistory = root.cpuHistory.concat([root.cpuPercent]).slice(-60)
        root._prevTotal = total
        root._prevTotalIdle = totalIdle
        root._prevInitialized = true

        var memLines = String(root._meminfoText).split("\n")
        var mem = {}
        for (var i = 0; i < memLines.length; i++) {
            var match = memLines[i].match(/^(MemTotal|MemAvailable|SwapTotal|SwapFree):\s+(\d+)\s+kB/)
            if (match) mem[match[1]] = Number(match[2]) * 1024
        }

        if (!(mem.MemTotal > 0) || mem.MemAvailable === undefined) {
            root.available = false
            root.error = "Incomplete /proc/meminfo data"
            return
        }

        root.ramTotal = mem.MemTotal
        root.ramUsed = Math.max(0, mem.MemTotal - mem.MemAvailable)
        root.ramPercent = Math.max(0, Math.min(100, root.ramUsed / root.ramTotal * 100))
        root.ramHistory = root.ramHistory.concat([root.ramPercent]).slice(-60)

        root.swapTotal = mem.SwapTotal || 0
        root.swapUsed = Math.max(0, root.swapTotal - (mem.SwapFree || 0))
        root.swapPercent = root.swapTotal > 0
            ? Math.max(0, Math.min(100, root.swapUsed / root.swapTotal * 100))
            : 0

        root.error = ""
        root.available = true
    }

    Component.onCompleted: root.refresh()
}
