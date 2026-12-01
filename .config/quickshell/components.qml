pragma Singleton

import QtQuick
import Quickshell
import QtQuick.Layouts

ShellRoot {

    component NerdIcon: Text {
        font.family: "JetBrainsMono Nerd Font Propo"
        font.pixelSize: 22
    }

    component CentralSpacer: Item { Layout.fillWidth: true }
    component InterItemSpacer: Item { implicitWidth: 60; }
    component EdgeSpacer: Item { implicitWidth: 90; }

}
