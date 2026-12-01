import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "../"

RowLayout {

    id: brightnessModule
    property var brightness: ""
    spacing: 8

    Process {
        id: brightnesProcess
        command: ["brightnessctl", "--machine-readable"]
        stdout: SplitParser {
            onRead: data => {
                brightnessModule.brightness = (data.split(","))[3];
            }
        }
    }
    Timer {
        interval: 2500
        running: true
        repeat: true
        onTriggered: brightnesProcess.running = true
    }

    CustomComponents.NerdIcon {
        text: "󰃞"
        color: Colours.text
        Layout.alignment: Qt.AlignVCenter
    }

    Text {
        text: brightnessModule.brightness
        color: Colours.text
        Layout.alignment: Qt.AlignVCenter
        font.family: "JetBrainsMono Nerd Font Propo"
        font.weight: 500
        font.pixelSize: 15
    }

}
