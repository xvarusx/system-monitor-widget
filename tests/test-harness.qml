import QtQuick 2.15

QtObject {
    Component.onCompleted: {
        console.log("harness: starting")
        var url = "/home/oussema/.config/omarchy/plugins/hwcard.system-monitor/theme/ThemeAdapter.qml"
        var component = Qt.createComponent(url)
        console.log("harness: component status =", component.status)
        if (component.status === Component.Ready) {
            var obj = component.createObject()
            console.log("harness: obj =", obj ? "ok" : "null")
            if (obj) {
                console.log("harness: cornerRadius =", obj.cornerRadius)
                console.log("harness: fontFamily =", obj.fontFamily)
            }
        }
        console.log("harness: done")
        Qt.quit()
    }
}
