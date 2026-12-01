pragma Singleton

import QtQuick
import Quickshell
import QtQuick.Layouts

ShellRoot {

    component NerdIcon: Text {
        anchors.centerIn: parent
        font.family: "JetBrainsMono Nerd Font Propo"
        font.pixelSize: 22
    }

    component Spacer: Item { Layout.fillWidth: true }

}
