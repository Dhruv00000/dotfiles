import QtQuick
import Quickshell
import QtQuick.Layouts
import "./modules"

ShellRoot {
    Variants {
        model: Quickshell.screens
        delegate: PanelWindow {

            anchors.top: true
            anchors.left: true
            anchors.right: true
            implicitHeight: 60

            Rectangle {
                color: Colours.background
                anchors.fill: parent

                RowLayout {

                    anchors.fill: parent


                    // Left-side modules
                    CustomComponents.EdgeSpacer {}
                    CapsLock {
                        Layout.alignment: Qt.AlignVCenter
                    }

                    CustomComponents.InterItemSpacer {}

                    Privacy {
                        Layout.alignment: Qt.AlignVCenter
                    }

                    CustomComponents.InterItemSpacer {}

                    Brightness {
                        Layout.alignment: Qt.AlignVCenter
                    }

                    CustomComponents.InterItemSpacer {}

                    Volume {
                        Layout.alignment: Qt.AlignVCenter
                    }


                    Item { Layout.fillWidth: true }


                    // Right-side modules
                    Battery {
                        Layout.alignment: Qt.AlignVCenter
                    }

                    CustomComponents.InterItemSpacer {}

                    Network {
                        Layout.alignment: Qt.AlignVCenter
                    }

                    CustomComponents.InterItemSpacer {}

                    Clock {
                        Layout.alignment: Qt.AlignVCenter
                    }

                    CustomComponents.InterItemSpacer {}

                    Item { // Empty space left for the bongocat
                        implicitWidth: 50
                    }
                    CustomComponents.EdgeSpacer {}

                }
            
                Applist {
                    anchors.centerIn: parent
                    screenName: screen ? screen.name : ""
                }
            }
        }
    }
}
