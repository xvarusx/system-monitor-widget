import QtQuick 2.15
import Quickshell.Io

// Network throughput from the active IPv4 default-route interface.
Item {
    id: root
    visible: false
    width: 0
    height: 0

    property string networkInterface: ""
    property real downloadBps: 0
    property real uploadBps: 0
    property string downloadDisplay: "0 B/s"
    property string uploadDisplay: "0 B/s"
    property var downloadHistory: []
    property var uploadHistory: []
    property bool available: false
    property string error: ""

    // Linux byte counters and millisecond timestamps can exceed 32-bit int.
    property real _prevRxBytes: 0
    property real _prevTxBytes: 0
    property double _prevTimeMs: 0

    property bool _routeLoading: false
    property bool _devLoading: false
    property bool _routeReady: false
    property bool _devReady: false
    property string _routeText: ""
    property string _devText: ""

    property FileView routeFile: FileView {
        path: "/proc/net/route"
        watchChanges: false
        printErrors: false
        onLoaded: {
            root._routeText = text()
            root._routeLoading = false
            root._routeReady = true
            root.tryCompute()
        }
        onLoadFailed: {
            root._routeLoading = false
            root.available = false
            root.error = "Failed to read /proc/net/route"
        }
    }

    property FileView devFile: FileView {
        path: "/proc/net/dev"
        watchChanges: false
        printErrors: false
        onLoaded: {
            root._devText = text()
            root._devLoading = false
            root._devReady = true
            root.tryCompute()
        }
        onLoadFailed: {
            root._devLoading = false
            root.available = false
            root.error = "Failed to read /proc/net/dev"
        }
    }

    property Timer refreshTimer: Timer {
        interval: 2000
        repeat: true
        running: true
        onTriggered: root.refresh()
    }

    function refresh() {
        if (root._routeLoading || root._devLoading) return
        root._routeReady = false
        root._devReady = false
        root._routeLoading = true
        root._devLoading = true
        root.routeFile.reload()
        root.devFile.reload()
    }

    function tryCompute() {
        if (!root._routeReady || !root._devReady) return
        root.computeMetrics()
        root._routeReady = false
        root._devReady = false
    }

    function detectInterface(routeText) {
        var lines = String(routeText).split("\n")
        var candidates = []
        for (var i = 1; i < lines.length; i++) {
            var parts = lines[i].trim().split(/\s+/)
            if (parts.length >= 8 && parts[1] === "00000000") {
                var flags = parseInt(parts[3], 16)
                if ((flags & 1) !== 0)
                    candidates.push({ name: parts[0], metric: Number(parts[6]) || 0 })
            }
        }
        candidates.sort(function(a, b) { return a.metric - b.metric })
        return candidates.length ? candidates[0].name : ""
    }

    function findInterfaceStats(devText, iface) {
        var lines = String(devText).split("\n")
        for (var i = 2; i < lines.length; i++) {
            var line = lines[i].trim()
            var colon = line.indexOf(":")
            if (colon < 0 || line.slice(0, colon).trim() !== iface) continue
            var fields = line.slice(colon + 1).trim().split(/\s+/)
            if (fields.length < 16) return null
            return { rx: Number(fields[0]), tx: Number(fields[8]) }
        }
        return null
    }

    function formatRate(bytesPerSecond) {
        if (bytesPerSecond < 1024) return bytesPerSecond.toFixed(1) + " B/s"
        if (bytesPerSecond < 1048576) return (bytesPerSecond / 1024).toFixed(1) + " KB/s"
        if (bytesPerSecond < 1073741824) return (bytesPerSecond / 1048576).toFixed(1) + " MB/s"
        return (bytesPerSecond / 1073741824).toFixed(2) + " GB/s"
    }

    function computeMetrics() {
        var iface = root.detectInterface(root._routeText)
        if (!iface) {
            root.available = false
            root.error = "No active IPv4 default route"
            return
        }
        var stats = root.findInterfaceStats(root._devText, iface)
        if (!stats || !isFinite(stats.rx) || !isFinite(stats.tx)) {
            root.available = false
            root.error = "Could not read counters for " + iface
            return
        }

        if (root.networkInterface !== iface) {
            root.networkInterface = iface
            root._prevRxBytes = 0
            root._prevTxBytes = 0
            root._prevTimeMs = 0
        }

        var now = Date.now()
        if (root._prevTimeMs > 0 && stats.rx >= root._prevRxBytes && stats.tx >= root._prevTxBytes) {
            var elapsed = now - root._prevTimeMs
            if (elapsed > 0) {
                root.downloadBps = (stats.rx - root._prevRxBytes) * 1000 / elapsed
                root.uploadBps = (stats.tx - root._prevTxBytes) * 1000 / elapsed
                root.downloadDisplay = root.formatRate(root.downloadBps)
                root.uploadDisplay = root.formatRate(root.uploadBps)
                root.downloadHistory = root.downloadHistory.concat([root.downloadBps]).slice(-60)
                root.uploadHistory = root.uploadHistory.concat([root.uploadBps]).slice(-60)
            }
        } else {
            root.downloadBps = 0
            root.uploadBps = 0
            root.downloadDisplay = "0 B/s"
            root.uploadDisplay = "0 B/s"
        }

        root._prevRxBytes = stats.rx
        root._prevTxBytes = stats.tx
        root._prevTimeMs = now
        root.available = true
        root.error = ""
    }

    Component.onCompleted: root.refresh()
}
