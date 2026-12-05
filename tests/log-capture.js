// Log-capture helper for tests.
// Intercepts Quickshell console.warn / console.error output, recording
// messages so graceful-degradation behavior (no repeating errors) can be
// asserted in tests.
//
// Usage in a QML test:
//   import "../tests/log-capture.js" as LogCapture
//   LogCapture.start()
//   // ... run scenario ...
//   var messages = LogCapture.messages()
//   LogCapture.stop()

.pragma library

var captured = []
var originalWarn = console.warn
var originalError = console.error

function start() {
    captured = []
    console.warn = function(msg) {
        captured.push({ level: "warn", message: String(msg), timestamp: new Date() })
        originalWarn.apply(console, arguments)
    }
    console.error = function(msg) {
        captured.push({ level: "error", message: String(msg), timestamp: new Date() })
        originalError.apply(console, arguments)
    }
}

function stop() {
    console.warn = originalWarn
    console.error = originalError
}

function messages() {
    return captured.slice()
}

function messageCount() {
    return captured.length
}

function messagesForLevel(level) {
    return captured.filter(function(m) { return m.level === level }).slice()
}

function hasRepeatedErrors() {
    var errors = messagesForLevel("error")
    // A repeated error is the same message appearing more than once
    var seen = {}
    for (var i = 0; i < errors.length; i++) {
        var key = errors[i].message
        if (seen[key]) return true
        seen[key] = true
    }
    return false
}

function clear() {
    captured = []
}
