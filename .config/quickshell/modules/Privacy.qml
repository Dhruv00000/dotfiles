import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

import "../"
import qs.services

RowLayout {
    id: privacyIndicator
    spacing: 12

    CustomComponents.NerdIcon {
        text: PrivacyService.micStatus === "disabled" ? "󰍭" : "󰍬"

        color: {
            if (PrivacyService.micStatus === "disabled") return Colours.danger;
            if (PrivacyService.micStatus === "in-use") return Colours.success;
            return Colours.text;
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            ToolTip {
                visible: parent.containsMouse && PrivacyService.micStatus === "in-use"
                text: "in use by: " + (PrivacyService.micApps || "Unknown App")
            }
        }
    }

    CustomComponents.NerdIcon {
        text: PrivacyService.cameraStatus === "disabled" ? "󱦿" : "󰵝"

        color: {
            if (PrivacyService.cameraStatus === "disabled") return Colours.danger;
            if (PrivacyService.cameraStatus === "in-use") return Colours.success;
            return Colours.text;
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            ToolTip {
                visible: parent.containsMouse && PrivacyService.cameraStatus === "in-use"
                text: "in use by: " + (PrivacyService.cameraApps || "Unknown App")
            }
        }
    }

    CustomComponents.NerdIcon {
        text: PrivacyService.screenStatus === "in-use" ? "󰄙" : "󰞊"
        color: PrivacyService.screenStatus === "in-use" ? Colours.success : Colours.danger

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            ToolTip {
                visible: parent.containsMouse && PrivacyService.screenStatus === "in-use"
                text: "in use by: " + (PrivacyService.screenApps || "Unknown App")
            }
        }
    }

    CustomComponents.NerdIcon {
        text: PrivacyService.desktopAudioStatus === "in-use" ? "󰋋" : "󰟎"
        color: PrivacyService.desktopAudioStatus === "in-use" ? Colours.success : Colours.danger

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            ToolTip {
                visible: parent.containsMouse && PrivacyService.desktopAudioStatus === "in-use"
                text: "in use by: " + (PrivacyService.desktopAudioApps || "Unknown App")
            }
        }
    }
}