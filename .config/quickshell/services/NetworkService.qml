pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: networkServiceRoot


    property string connectionType: "disconnected"
    property int signalStrength: 0


    Process {
        id: networkChangeMonitor
        command: ["nmcli", "monitor"]
        running: true
        stdout: SplitParser { onRead: mainProcessTimer.restart() }
        onRunningChanged: { if (!running) monitorLifeLineTimer.start(); }
    }

    Timer {
        id: monitorLifeLineTimer
        interval: 2000
        repeat: false
        onTriggered: networkChangeMonitor.running = true
    }

    Timer {
        interval: 8000
        running: networkServiceRoot.connectionType === "wifi"
        repeat: true
        onTriggered: mainProcess.running = true
    }

    Timer {
        id: mainProcessTimer
        interval: 250 // periodic polling as a fallback for when the monitor process doesnt work.
        repeat: false
        onTriggered: mainProcess.running = true
    }


    Process {
        id: mainProcess
        command: [
            "sh", "-c",
            "dev=$(nmcli --terse --fields TYPE,STATE device | grep --extended-regexp '^(ethernet|wifi):connected' | sort | head --lines 1); " +
            "sig=$(nmcli --terse --fields IN-USE,SIGNAL dev wifi | grep '^\\*' | head --lines 1); " +
            "printf 'DEV:%s\\nSIG:%s\\n' \"$dev\" \"$sig\""
        ]
        running: true

        stdout: StdioCollector {
            onStreamFinished: {
                let connection_type = "disconnected";
                let signal_strength = 0;

                for (const outputLine of text.trim().split("\n")) {
                    if (outputLine.startsWith("DEV:")) {
                        const device = outputLine.slice(4);
                        if (device.startsWith("ethernet:")) {
                            connection_type = "ethernet";
                        } else if (device.startsWith("wifi:")) {
                            connection_type = "wifi";
                        }
                    } else if (outputLine.startsWith("SIG:")) {
                        const outputParts = outputLine.slice(4).split(":");
                        if (outputParts.length >= 2) { signal_strength = parseInt(outputParts[1], 10) || 0; }
                    }
                }

                networkServiceRoot.connectionType = connection_type;
                networkServiceRoot.signalStrength = connection_type === "wifi" ? signal_strength : 0;
            }
        }
    }
}