pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire

Singleton {
    id: privacyServiceRoot

    readonly property string micStatus: {
        const audioSource = Pipewire.defaultAudioSource;
        if (!audioSource || (audioSource.ready && audioSource.audio && audioSource.audio.muted)) { return "disabled"; }
        return privacyServiceRoot._activeMicApps.length > 0 ? "in-use" : "idle";
    }
    readonly property string micApps: privacyServiceRoot._activeMicApps.join(", ")

    property string cameraStatus: "disabled"
    property string cameraApps: ""


    readonly property var _micStreamNodes: {
        const micUsers = [];
        if (!Pipewire.ready || !Pipewire.nodes) return micUsers;
        const pipewireNodes = Pipewire.nodes.values;
        for (let i = 0; i < pipewireNodes.length; i++) {
            const pipewireNode = pipewireNodes[i];
            if (pipewireNode && pipewireNode.isStream && pipewireNode.audio && pipewireNode.isSink) { micUsers.push(n); }
        }
        return micUsers;
    }

    PwObjectTracker {
        objects: {
            const objs = privacyServiceRoot._micStreamNodes.slice();
            if (Pipewire.defaultAudioSource) objs.push(Pipewire.defaultAudioSource);
            return objs;
        }
    }

    readonly property var _activeMicApps: {
        const apps = [];
        const isAppAlreadyDetected = {};
        const nodes = privacyServiceRoot._micStreamNodes;

        for (let i = 0; i < nodes.length; i++) {
            const node = nodes[i];
            if (!node || !node.ready) continue;

            const nodeProperties = node.properties || {};

            if (nodeProperties["stream.capture.sink"] === "true") continue; // TODO: add another indicator for screen capture

            const name = nodeProperties["application.name"] || node.nickname || node.description || node.name || "Unknown App";
            if (!isAppAlreadyDetected[name]) {
                isAppAlreadyDetected[name] = true;
                apps.push(name);
            }
        }
        return apps;
    }


    function refreshCamera() { cameraDebounce.restart(); }

    Timer {
        id: cameraDebounce
        interval: 150
        repeat: false
        onTriggered: cameraDetector.running = true
    }

    Process {
        id: cameraDetector
        command: ["sh", "-c", "$HOME/.config/quickshell/scripts/camera_detector.sh"]
        running: true

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const cameraCommandOutput = JSON.parse(text.trim());
                    privacyServiceRoot.cameraStatus = cameraCommandOutput.status || "disabled";
                    privacyServiceRoot.cameraApps = cameraCommandOutput.apps || "";
                } catch (e) {
                    privacyServiceRoot.cameraStatus = "disabled";
                    privacyServiceRoot.cameraApps = "";
                }
            }
        }
    }

    Process {
        id: cameraInotifyProcess
        command: [
            "sh", "-c",
            "command -v inotifywait >/dev/null 2>&1 || exit 127; " +
            "set -- /dev/video*; [ -e \"$1\" ] || exit 0; " +
            "exec inotifywait --monitor --quiet --exclude open --exclude close \"$@\""
        ]
        running: true

        stdout: SplitParser { onRead: privacyServiceRoot.refreshCamera() }

        onExited: (exitCode, exitStatus) => {
            if (exitCode === 127) {
                console.warn("PrivacyService: inotifywait not found (install inotify-tools); falling back to camera polling");
                cameraFallbackPoll.running = true;
            }
        }
    }

    Process {
        id: cameraUdevProcess
        command: ["udevadm", "monitor", "--udev", "--subsystem-match=video4linux"]
        running: true

        stdout: SplitParser {
            onRead: line => {
                if (line.includes("video4linux")) {
                    privacyServiceRoot.refreshCamera();
                    cameraInotifyProcess.running = false;
                    inotifyRestartDelay.restart();
                }
            }
        }
    }

    Timer {
        id: inotifyRestartDelay
        interval: 300
        repeat: false
        onTriggered: cameraInotifyProcess.running = true
    }

    Timer {
        id: cameraFallbackPoll
        interval: 3000
        running: false
        repeat: true
        onTriggered: cameraDetector.running = true
    }
}