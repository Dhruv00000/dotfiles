import QtQuick
import Quickshell
import "../"
import qs.services

Item {
    id: capsLockModule

    property bool isON: CapsLockService.isCapsLockON

    implicitWidth: indicatorGlyph.implicitWidth
    implicitHeight: indicatorGlyph.implicitHeight

    CustomComponents.NerdIcon {
        id: indicatorGlyph
        text: "󰪛"
        color: {
            if (isON) { return Colours.success; }
            return Colours.danger
        }
        anchors.centerIn: parent
    }
}