pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

QtObject {
    id: root

    property var _workspaces: ({})
    property var _windows: ({})
    property int revision: 0

    function windowsForOutput(outputName) {
        let activeWsId = null;

        // Prefer the active workspace on this bar's monitor
        if (outputName) {
            for (const key in _workspaces) {
                const ws = _workspaces[key];
                if (ws.output === outputName && ws.is_active) {
                    activeWsId = ws.id;
                    break;
                }
            }
        }

        // Fallback to the globally focused workspace
        if (activeWsId === null) {
            for (const key in _workspaces) {
                const ws = _workspaces[key];
                if (ws.is_focused) {
                    activeWsId = ws.id;
                    break;
                }
            }
        }

        if (activeWsId === null) return [];

        const list = [];
        for (const key in _windows) {
            const w = _windows[key];
            if (w.workspace_id === activeWsId) {
                list.push(w);
            }
        }

        // Floating windows have pos_in_scrolling_layout === null; put them at the right end.
        list.sort((a, b) => {
            const posA = a.layout && a.layout.pos_in_scrolling_layout;
            const posB = b.layout && b.layout.pos_in_scrolling_layout;

            if (posA && posB) {
                if (posA[0] !== posB[0]) return posA[0] - posB[0];
                if (posA[1] !== posB[1]) return posA[1] - posB[1];
                return a.id - b.id;
            }
            if (posA && !posB) return -1;
            if (!posA && posB) return 1;
            return a.id - b.id;
        });

        return list;
    }

    function _handleEvent(line) {
        if (!line || !line.trim()) return;

        let ev;
        try {
            ev = JSON.parse(line);
        } catch (e) {
            return;
        }

        if (ev.WorkspacesChanged) {
            const next = {};
            for (const ws of ev.WorkspacesChanged.workspaces) {
                next[ws.id] = ws;
            }
            _workspaces = next;
            revision++;
        } else if (ev.WorkspaceActivated) {
            const { id, focused } = ev.WorkspaceActivated;
            const target = _workspaces[id];
            if (target) {
                const out = target.output;
                for (const key in _workspaces) {
                    const ws = _workspaces[key];
                    if (ws.output === out) ws.is_active = (ws.id === id);
                    if (focused) ws.is_focused = (ws.id === id);
                }
                revision++;
            }
        } else if (ev.WindowsChanged) {
            const next = {};
            for (const w of ev.WindowsChanged.windows) {
                next[w.id] = w;
            }
            _windows = next;
            revision++;
        } else if (ev.WindowOpenedOrChanged) {
            const w = ev.WindowOpenedOrChanged.window;
            if (w.is_focused) {
                for (const key in _windows) {
                    _windows[key].is_focused = false;
                }
            }
            _windows[w.id] = w;
            revision++;
        } else if (ev.WindowClosed) {
            delete _windows[ev.WindowClosed.id];
            revision++;
        } else if (ev.WindowFocusChanged) {
            const focusId = ev.WindowFocusChanged.id;
            for (const key in _windows) {
                _windows[key].is_focused = (_windows[key].id === focusId);
            }
            revision++;
        } else if (ev.WindowLayoutsChanged) {
            for (const change of ev.WindowLayoutsChanged.changes) {
                const winId = change[0];
                const layout = change[1];
                if (_windows[winId]) {
                    _windows[winId].layout = layout;
                }
            }
            revision++;
        } else if (ev.WindowUrgencyChanged) {
            const { id, urgent } = ev.WindowUrgencyChanged;
            if (_windows[id]) {
                _windows[id].is_urgent = urgent;
                revision++;
            }
        }
    }

    property Process _stream: Process {
        command: ["niri", "msg", "--json", "event-stream"]
        running: true

        stdout: SplitParser {
            onRead: data => root._handleEvent(data)
        }

        onExited: root._restartTimer.start()
    }

    property Timer _restartTimer: Timer {
        interval: 1000
        repeat: false
        onTriggered: root._stream.running = true
    }
}