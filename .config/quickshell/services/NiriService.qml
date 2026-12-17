pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

QtObject {

    id: niriServiceRoot

    property var _workspaces: ({})
    property var _windows: ({})
    property int revision: 0


    function focusedWindows() {

        let active_workspace_ID = null;
        for (const key in _workspaces) {
            const workspace = _workspaces[key];
            if (workspace.is_focused) {
                active_workspace_ID = workspace.id;
                break;
            }
        }
        if (active_workspace_ID === null) { return []; }

        const list_of_windows = [];
        for (const key in _windows) {
            const window = _windows[key];
            if (window.workspace_id === active_workspace_ID && !window.is_floating) { list_of_windows.push(window); }
        }
        list_of_windows.sort((a, b) => {
            const posA = a.layout && a.layout.pos_in_scrolling_layout;
            const posB = b.layout && b.layout.pos_in_scrolling_layout;
            if (posA && posB) { if (posA[0] !== posB[0]) return posA[0] - posB[0]; }
        });
        return list_of_windows;

    }


    property Timer _restartTimer: Timer {
        interval: 1000
        repeat: false
        onTriggered: niriServiceRoot._stream.running = true
    }

    property Process _stream: Process {

        command: ["niri", "msg", "--json", "event-stream"]
        running: true

        stdout: SplitParser {
            onRead: event_json => {
                if (!event_json?.trim()) { return; }

                let event;
                try { event = JSON.parse(event_json); }
                catch (e) { return; }

                if (event.WorkspacesChanged) {
                    const _workspaces_new = {};
                    for (const workspace of event.WorkspacesChanged.workspaces) { _workspaces_new[workspace.id] = workspace; }
                    _workspaces = _workspaces_new;
                    revision ++;
                } else if (event.WorkspaceActivated) {
                    const { id, focused } = event.WorkspaceActivated;
                    if (focused) {
                        for (const key in _workspaces) { _workspaces[key].is_focused = (_workspaces[key].id === id); }
                        revision ++;
                    }
                } else if (event.WindowsChanged) {
                    const _windows_new = {};
                    for (const window of event.WindowsChanged.windows) { _windows_new[window.id] = window; }
                    _windows = _windows_new;
                    revision ++;
                } else if (event.WindowOpenedOrChanged) {
                    const new_window = event.WindowOpenedOrChanged.window;
                    if (new_window.is_focused) {
                        for (const key in _windows) { _windows[key].is_focused = false; }
                    }
                    _windows[new_window.id] = new_window;
                    revision ++;
                } else if (event.WindowClosed) {
                    delete _windows[event.WindowClosed.id];
                    revision ++;
                } else if (event.WindowFocusChanged) {
                    const focused_window_ID = event.WindowFocusChanged.id;
                    for (const key in _windows) { _windows[key].is_focused = (_windows[key].id === focused_window_ID); }
                    revision ++;
                } else if (event.WindowLayoutsChanged) {
                    for (const change of event.WindowLayoutsChanged.changes) {
                        const changed_window_ID = change[0];
                        const changed_layout = change[1];
                        if (_windows[changed_window_ID]) { _windows[changed_window_ID].changed_layout = changed_layout; }
                    }
                    revision ++;
                } else if (event.WindowUrgencyChanged) {
                    const { changed_window_ID, urgency_status } = event.WindowUrgencyChanged;
                    if (_windows[changed_window_ID]) {
                        _windows[changed_window_ID].is_urgent = urgency_status;
                        revision ++;
                    }
                }
            }
        }

        onExited: niriServiceRoot._restartTimer.start()
    }

}