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

    readonly property string screenStatus: (privacyServiceRoot._screenSourceNodes.length > 0 || privacyServiceRoot._activeScreenApps.length > 0)
        ? "in-use"
        : "idle"
    readonly property string screenApps: privacyServiceRoot._activeScreenApps.join(", ")

    readonly property string desktopAudioStatus: privacyServiceRoot._activeDesktopAudioApps.length > 0 ? "in-use" : "idle"
    readonly property string desktopAudioApps: privacyServiceRoot._activeDesktopAudioApps.join(", ")


    readonly property var _audioCaptureNodes: {
        const audioCapturers = [];
        if (!Pipewire.ready || !Pipewire.nodes) { return audioCapturers };
        const pipewireNodes = Pipewire.nodes.values;
        for (let i = 0; i < pipewireNodes.length; i++) {
            const pipewireNode = pipewireNodes[i];
            if (pipewireNode && pipewireNode.isStream && pipewireNode.audio && pipewireNode.isSink) { audioCapturers.push(pipewireNode); }
        }
        return audioCapturers;
    }

    readonly property var _videoStreamNodes: {
        const videoStreams = [];
        if (!Pipewire.ready || !Pipewire.nodes) return videoStreams;
        const pipewireNodes = Pipewire.nodes.values;
        for (let i = 0; i < pipewireNodes.length; i++) {
            const pipewireNode = pipewireNodes[i];
            if (pipewireNode && pipewireNode.isStream && !pipewireNode.audio) {
                videoStreams.push(pipewireNode);
            }
        }
        return videoStreams;
    }

    PwObjectTracker {
        objects: {
            const objs = privacyServiceRoot._audioCaptureNodes.concat(privacyServiceRoot._videoStreamNodes);
            if (Pipewire.defaultAudioSource) objs.push(Pipewire.defaultAudioSource);
            return objs;
        }
    }

    readonly property var _desktopAudioNodeIDs: {
        const ids = {};
        const nodes = privacyServiceRoot._audioCaptureNodes;

        for (let i = 0; i < nodes.length; i++) {
            const node = nodes[i];
            if (!node || !node.ready) { continue; }

            const nodeProperties = node.properties || {};
            if (nodeProperties["stream.capture.sink"] === "true" || ((nodeProperties["target.object"] || nodeProperties["node.target"] || "").toLowerCase()).endsWith(".monitor")) {
                ids[node.id] = true;
            }
        }

        if (Pipewire.linkGroups) {
            const linkGroups = Pipewire.linkGroups.values;
            for (let i = 0; i < linkGroups.length; i++) {
                const linkGroup = linkGroups[i];
                if (!linkGroup || !linkGroup.source || !linkGroup.target) { continue };
                const sourceNode = linkGroup.source;
                if (!sourceNode.isStream && sourceNode.audio && sourceNode.isSink) { ids[linkGroup.target.id] = true; }
            }
        }

        return ids;
    }

    readonly property var _activeMicApps: {
        const apps = [];
        const isAppAlreadyDetected = {};
        const nodes = privacyServiceRoot._audioCaptureNodes;
        const desktopIDs = privacyServiceRoot._desktopAudioNodeIDs;

        for (let i = 0; i < nodes.length; i++) {
            const node = nodes[i];
            if (!node || !node.ready || desktopIDs[node.id]) { continue };

            const name = (node.properties || {})["application.name"] || node.nickname || node.description || node.name || "Unknown App";
            if (!isAppAlreadyDetected[name]) {
                isAppAlreadyDetected[name] = true;
                apps.push(name);
            }
        }
        return apps;
    }

    readonly property var _activeDesktopAudioApps: {
        const apps = [];
        const isAppAlreadyDetected = {};
        const nodes = privacyServiceRoot._audioCaptureNodes;

        for (let i = 0; i < nodes.length; i++) {
            const node = nodes[i];
            if (!node || !node.ready || !(privacyServiceRoot._desktopAudioNodeIDs)[node.id]) { continue; }

            const name = (node.properties || {})["application.name"] || node.nickname || node.description || node.name || "Unknown App";
            if (!isAppAlreadyDetected[name]) {
                isAppAlreadyDetected[name] = true;
                apps.push(name);
            }
        }
        return apps;
    }

    readonly property var _screenSourceNodes: {
        const sources = [];
        const nodes = privacyServiceRoot._videoStreamNodes;

        for (let i = 0; i < nodes.length; i++) {
            const node = nodes[i];
            if (!node || node.isSink) { continue; }

            const nodeName = (node.name || "").toLowerCase();
            const mediaClass = (node.ready && node.properties && node.properties["media.class"]) || "";

            if ((!node.ready || mediaClass === "" || mediaClass === "Stream/Output/Video") && (nodeName === "niri" || nodeName.includes("xdg-desktop-portal") || nodeName.includes("screencast"))) {
                sources.push(node);
            }
        }
        return sources;
    }

    readonly property var _activeScreenApps: {
        const apps = [];
        const isAppAlreadyDetected = {};
        const sources = privacyServiceRoot._screenSourceNodes;
        const sourceCount = sources.length;
        if (sourceCount === 0 || !Pipewire.linkGroups) { return apps; }

        const sourceIDs = {};
        for (let i = 0; i < sourceCount; i++) { sourceIDs[sources[i].id] = true; }

        const linkGroups = Pipewire.linkGroups.values;
        for (let i = 0; i < linkGroups.length; i++) {
            const linkGroup = linkGroups[i];
            if (!linkGroup || !linkGroup.source || !linkGroup.target) continue;
            if (!sourceIDs[linkGroup.source.id]) continue;

            const targetNode = linkGroup.target;
            const name = ((targetNode.ready && targetNode.properties) ? targetNode.properties : {})["application.name"] || targetNode.nickname || targetNode.description || targetNode.name || "Unknown App";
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
            "exec inotifywait --monitor --quiet --event open --event close \"$@\""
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