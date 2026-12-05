pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: capsLockServiceRoot
    property bool isCapsLockON: false

    function refresh() {
        syncProc.running = true;
    }

    Process {
        id: syncProc
        command: ["sh", "-c", "grep --quiet '^1$' /sys/class/leds/*::capslock/brightness 2>/dev/null && echo 1 || echo 0"]
        running: true
        stdout: SplitParser {
            onRead: data => { capsLockServiceRoot.isCapsLockON = (data.trim() === "1"); }
        }
    }

    // Small delay before reading the sysfs LED file to ensure that the kernel has updated it.
    Timer {
        id: syncDelay
        interval: 50
        repeat: false
        onTriggered: capsLockServiceRoot.refresh()
    }

    Process {
        id: keyStream
        command: ["stdbuf", "-oL", "libinput", "debug-events", "--show-keycodes"]
        running: true

        stdout: SplitParser {
            onRead: line => {
                if (line.includes("KEY_CAPSLOCK") && line.includes("pressed")) { syncDelay.restart(); }
            }
        }

        stderr: SplitParser { onRead: err => console.warn("CapsLockService:", err) }

        // Periodic polling as a fallback.
        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0) {
                console.warn("CapsLockService: libinput exited with code", exitCode, "- using sysfs polling fallback");
                fallbackPoll.running = true;
            }
        }
    }

    Timer {
        id: fallbackPoll
        interval: 500
        running: false
        repeat: true
        onTriggered: capsLockServiceRoot.refresh()
    }
}