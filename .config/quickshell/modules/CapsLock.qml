import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "../"

RowLayout {

    id: capsLockModule

    Process {
        id: capsLockProcess
        command: ["sh", "-c", "cat /sys/class/leds/input*::capslock/brightness | head --lines=1"]
        running: true
        stdout: StdioCollector { id: capsLockState }
    }
    Timer {
        interval: 3000
        running: true
        repeat: true
        onTriggered: capsLockProcess.running = true
    }
    readonly property var isCapslockOn: capsLockState.text.trim()

    CustomComponents.NerdIcon {
        Layout.alignment: Qt.AlignVCenter

        text: "󰪛"
        color: {
            if (capsLockModule.isCapslockOn === "1") {
                return Colours.success;
            }
            return Colours.danger
        }
    }

}
