import QtQuick
import Quickshell

import "../"
import qs.services

Item {
    id: networkModuleRoot

    implicitWidth: networkGlyph.implicitWidth
    implicitHeight: networkGlyph.implicitHeight
    
    property string connectionType: NetworkService.connectionType
    property int signalStrength: NetworkService.signalStrength

    CustomComponents.NerdIcon {
        id: networkGlyph
        text: {
            if (networkModuleRoot.connectionType === "ethernet") { return "󰈀" };
            if (networkModuleRoot.connectionType === "disconnected") { return "󰤭" };
            if (networkModuleRoot.signalStrength >= 80) { return "󰤨" };
            if (networkModuleRoot.signalStrength >= 60) { return "󰤥" };
            if (networkModuleRoot.signalStrength >= 40) { return "󰤢" };
            if (networkModuleRoot.signalStrength >= 20) { return "󰤟" };
            return "󰤯";
        }
        color: {
            if (networkModuleRoot.connectionType === "ethernet") { return Colours.success; }
            if (networkModuleRoot.connectionType === "wifi") {
                if (networkModuleRoot.signalStrength < 25) { return Colours.danger; }
                if (networkModuleRoot.signalStrength < 50) { return Colours.warning; }
                return Colours.success;
            }
            return Colours.danger
        }
        anchors.centerIn: parent
    }
}