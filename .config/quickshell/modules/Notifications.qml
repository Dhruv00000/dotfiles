import QtQuick
import QtQuick.Layouts
import Quickshell
import "../"
import qs.services

RowLayout {
    id: notificationsModule
    spacing: 8

    readonly property int notificationCount: NotificationService.notificationCount
    readonly property bool hasNotifications: notificationCount > 0

    CustomComponents.NerdIcon {
        text: notificationsModule.hasNotifications ? "󰂞" : "󰂜"
        color: Colours.text
        Layout.alignment: Qt.AlignVCenter
    }

    Text {
        visible: notificationsModule.hasNotifications
        text: notificationsModule.notificationCount
        color: Colours.text
        font.family: "JetBrainsMono Nerd Font Propo"
        font.weight: 500
        font.pixelSize: 15
        Layout.alignment: Qt.AlignVCenter
    }
}