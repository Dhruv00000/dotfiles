import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "../"

RowLayout {

    id: brightnessModule
    spacing: 8


    readonly property string devicePath: "/sys/class/backlight/nvidia_wmi_ec_backlight"
    FileView {
        id: brightnessData
        path: brightnessModule.devicePath + "/brightness"
    }
    FileView {
        id: maximumBirghtnessData
        path: brightnessModule.devicePath + "/max_brightness"
    }

    readonly property int brightnessPercentage: { return Math.round(((parseInt(brightnessData.text().trim()) || 0) / (parseInt(maximumBirghtnessData.text().trim()) || 100)) * 100); }

    Process {
        command: ["udevadm", "monitor", "--udev", "--subsystem-match=backlight"]
        running: true
        stdout: SplitParser { onRead: () => brightnessData.reload() }
    }


    CustomComponents.NerdIcon {
        text: "󰃞"
        color: Colours.text
        Layout.alignment: Qt.AlignVCenter
    }

    Text {
        text: brightnessModule.brightnessPercentage + "%"
        color: Colours.text
        Layout.alignment: Qt.AlignVCenter
        font.family: "JetBrainsMono Nerd Font Propo"
        font.weight: 500
        font.pixelSize: 15
    }

}