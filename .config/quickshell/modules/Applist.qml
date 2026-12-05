import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets

import "../"
import qs.services

Row {
    id: appList
    property string screenName: ""
    spacing: 16


    readonly property var windows: {
        void NiriService.revision;
        return NiriService.windowsForOutput(appList.screenName);
    }


    function resolveGlyph(appID) {
        if (!appID) return "";

        const id = appID.toLowerCase();
        if (id === "kitty") return "";
        if (id === "codium") return "󰘦";
        if (id === "thunar") return "";
        if (id === "zen") return "";

        return "";
    }

    function resolveImage(appID) {
        if (!appID) return "";

        const desktopEntry = (typeof DesktopEntries.heuristicLookup === "function") ? DesktopEntries.heuristicLookup(appID) : DesktopEntries.byId(appID);
        if (desktopEntry && desktopEntry.icon) {
            const pathToIcon = Quickshell.iconPath(desktopEntry.icon, true);
            if (pathToIcon) { return pathToIcon };
        }

        const directPath = Quickshell.iconPath(appID, true) || Quickshell.iconPath(appID.toLowerCase(), true);
        if (directPath) { return directPath };

        // Handles reverse-DNS app IDs
        if (appID.includes(".")) {
            const last = appID.split(".").pop();
            return Quickshell.iconPath(last, true) || Quickshell.iconPath(last.toLowerCase(), true);
        }

        return "";
    }


    Repeater {
        model: appList.windows

        delegate: Item {
            id: appTile
            required property var modelData

            readonly property string customGlyph: appList.resolveGlyph(modelData.app_id)
            readonly property string iconSource: customGlyph === "" ? appList.resolveImage(modelData.app_id) : ""
            readonly property bool isFocused: Boolean(modelData.is_focused)
            readonly property bool isUrgent: Boolean(modelData.is_urgent)
            readonly property bool isGlyphUnavailable: iconSource !== "" && iconImg.status === Image.Ready

            width: 28
            height: 34

            CustomComponents.NerdIcon {
                anchors.centerIn: parent
                text: appTile.customGlyph !== "" ? appTile.customGlyph : "󰣆"
                visible: !appTile.isGlyphUnavailable
                color: {
                    if (appTile.isUrgent) return Colours.danger;
                    if (appTile.isFocused) return Colours.accent;
                    return Colours.text;
                }
                font.pixelSize: 26
            }

            IconImage {
                id: iconImg
                anchors.centerIn: parent
                implicitSize: 26
                source: appTile.iconSource
                mipmap: true
                visible: appTile.iconSource !== "" && status !== Image.Error
            }
            Rectangle {
                anchors.bottom: parent.bottom
                anchors.horizontalCenter: parent.horizontalCenter
                width: 16
                height: 2
                visible: appTile.isGlyphUnavailable && (appTile.isFocused || appTile.isUrgent)
                color: appTile.isUrgent ? Colours.danger : Colours.accent
            }
        }
    }
}