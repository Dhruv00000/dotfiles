pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: notificationServiceRoot

    property int notificationCount: 0

    Process {
        id: notificationWatcher
        command: ["swaync-client", "--subscribe"]
        running: true

        stdout: SplitParser {
            onRead: line => {
                if (!line?.trim()) return;

                try { notificationServiceRoot.notificationCount = JSON.parse(line).count || 0; }
                catch (e) {}
            }
        }

        onExited: restartTimer.start()
    }
    Timer {
        id: restartTimer
        interval: 1000
        repeat: false
        onTriggered: notificationWatcher.running = true
    }
}