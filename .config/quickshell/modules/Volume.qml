import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire
import "../"

RowLayout {

    id: volumeModule
    spacing: 8

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property int volumePercentage: Math.round((sink?.audio?.volume ?? 0) * 100)
    readonly property bool isMuted: ((sink?.audio?.muted) || (volumePercentage == 0)) ?? false
    PwObjectTracker {
        objects: [volumeModule.sink]
    }

    CustomComponents.NerdIcon {
        text: {
            if (volumePercentage >= 50) { return "󰕾"; }
            if (!isMuted) { return "󰖀"; }
            return "";
        }
        color: {
            if (isMuted) { return Colours.danger; }
            return Colours.text;
        }
        Layout.alignment: Qt.AlignVCenter
    }

    Text {
        text: {
            if (!isMuted) { return volumeModule.volumePercentage + "%"; }
            return "0%";
        }
        color: {
            if (isMuted) { return Colours.danger; }
            return Colours.text;
        }
        font.family: "JetBrainsMono Nerd Font Propo"
        font.weight: 500
        font.pixelSize: 15
        Layout.alignment: Qt.AlignVCenter
    }

}
