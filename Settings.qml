import Quickshell
import Quickshell.Io
import QtQuick

// Settings: loads settings.json next to shell.qml, with defaults and validation
// git-ignored; settings.example.json is committed

Item {
    id: root
    visible: false
    width: 0
    height: 0

    readonly property string settingsPath: Quickshell.shellDir + "/settings.json"

    FileView {
        id: settingsFile
        path: root.settingsPath
        watchChanges: true
        preload: true

        JsonAdapter {
            id: data

            property string screenName: ""
            property string corner: "top-right"
            property int offsetX: 30
            property int offsetY: 75
            property int width: 480
            property int height: 760
        }

        onAdapterUpdated: writeAdapter()
        onLoaded: {
            console.log("hw-card: settings loaded from", root.settingsPath)
            for (let i = 0; i < Quickshell.screens.length; i++)
                console.log("hw-card: available monitor:", Quickshell.screens[i].name)
        }
        onLoadFailed: {
            console.warn("hw-card: settings could not be loaded; writing defaults:", error)
            writeAdapter()
        }
        onFileChanged: reload()
        onSaveFailed: error => console.warn("hw-card: could not save settings:", error)
    }

    // Resolve the configured monitor by name on every screen-list change.
    // Do not retain a ShellScreen object after its monitor is disconnected.
    readonly property var selectedScreen: {
        const screens = Quickshell.screens
        if (!screens || screens.length === 0)
            return null

        for (let i = 0; i < screens.length; i++) {
            if (data.screenName !== "" && screens[i].name === data.screenName)
                return screens[i]
        }
        return screens[0]
    }

    readonly property string screenName: data.screenName
    readonly property string corner: data.corner
    readonly property int offsetX: data.offsetX
    readonly property int offsetY: data.offsetY
    readonly property int widgetWidth: Math.max(480, data.width)
    readonly property int widgetHeight: Math.max(760, data.height)
}