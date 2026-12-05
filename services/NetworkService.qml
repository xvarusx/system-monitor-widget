import QtQuick 2.15
import Quickshell.Io

// NetworkService: network throughput from /proc/net/dev for default-route
// interface (detected from /proc/net/route). File-based, no process spawn.
// Every 2 s cadence. Exposes NetworkMetric per data-model.md.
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

    property int _prevRxBytes: 0
    property int _prevTxBytes: 0
    property int _prevTimeMs: 0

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
        onLoaded: { root._routeText = text(); root._routeLoading = false; root._routeReady = true; root.tryCompute() }
        onLoadFailed: { root._routeLoading = false; root.available = false; root.error = "Failed to load /proc/net/route" }
    }

    property FileView devFile: FileView {
        path: "/proc/net/dev"
        watchChanges: false
        printErrors: false
        onLoaded: { root._devText = text(); root._devLoading = false; root._devReady = true; root.tryCompute() }
        onLoadFailed: { root._devLoading = false; root.available = false; root.error = "Failed to load /proc/net/dev" }
    }

    property Timer refreshTimer: Timer {
        interval: 2000
        repeat: true
        running: true
        onTriggered: root.refresh()
    }

    function refresh() {
        if (root._routeLoading || root._devLoading) return
        root._routeReady = false; root._devReady = false
        root._routeLoading = true; root._devLoading = true
        root.routeFile.path = "/proc/net/route"
        root.devFile.path = "/proc/net/dev"
    }

    function tryCompute() {
        if (!root._routeReady || !root._devReady) return
        root.computeMetrics(); root._routeReady = false; root._devReady = false
    }

    function detectInterface(routeText) {
        var lines = String(routeText).split("\n")
        for (var i = 1; i < lines.length; i++) {
            var parts = lines[i].split(/\s+/)
            if (parts.length >= 2 && parts[1] === "00000000") return parts[0]
        }
        return ""
    }

    function findInterfaceStats(devText, iface) {
        var lines = String(devText).split("\n")
        for (var i = 2; i < lines.length; i++) {
            var line = lines[i].trim()
            if (line.indexOf(iface + ":") === 0) {
                var parts = line.split(/\s+/)
                return { rx: Number(parts[1]) || 0, tx: Number(parts[9]) || 0 }
            }
        }
        return null
    }

    function formatRate(bps) {
        if (bps < 1024) return bps.toFixed(1) + " B/s"
        if (bps < 1048576) return (bps / 1024).toFixed(1) + " KB/s"
        return (bps / 1048576).toFixed(1) + " MB/s"
    }

    function computeMetrics() {
        root.error = ""; root.available = true
        var newIface = root.detectInterface(root._routeText)
        if (newIface === "") { root.available = false; root.error = "No default route interface"; return }
        if (root.networkInterface !== newIface) { root.networkInterface = newIface; root._prevRxBytes = 0; root._prevTxBytes = 0; root._prevTimeMs = 0 }
        var stats = root.findInterfaceStats(root._devText, root.networkInterface)
        if (!stats) { root.available = false; root.error = "Interface " + root.networkInterface + " not found"; return }
        var nowMs = Date.now()
        if (root._prevTimeMs > 0) {
            var elapsedMs = nowMs - root._prevTimeMs
            if (elapsedMs > 0) {
                root.downloadBps = Math.max(0, (stats.rx - root._prevRxBytes) * 1000 / elapsedMs)
                root.uploadBps = Math.max(0, (stats.tx - root._prevTxBytes) * 1000 / elapsedMs)
                root.downloadDisplay = root.formatRate(root.downloadBps)
                root.uploadDisplay = root.formatRate(root.uploadBps)
                root.downloadHistory.push(root.downloadBps)
                if (root.downloadHistory.length > 60) root.downloadHistory.shift()
                root.uploadHistory.push(root.uploadBps)
                if (root.uploadHistory.length > 60) root.uploadHistory.shift()
            }
        }
        root._prevRxBytes = stats.rx; root._prevTxBytes = stats.tx; root._prevTimeMs = nowMs
    }

    Component.onCompleted: root.refresh()
}
