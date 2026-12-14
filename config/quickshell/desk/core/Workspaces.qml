pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland

// The numbered workspaces of Hyprland, in order. Special workspaces are left out.
Singleton {
    readonly property var list: [...Hyprland.workspaces.values].filter(w => w.id > 0).sort((a, b) => a.id - b.id)

    // Whether `workspace` is the one displayed on the screen named `screenName`.
    function shownOn(workspace, screenName: string): bool {
        return workspace.active && workspace.monitor?.name === screenName;
    }

    // Quickshell only learns the workspace of a window from some events, so the windows of each
    // workspace are read again at start and whenever a window opens, closes or moves.
    Component.onCompleted: Hyprland.refreshToplevels()

    // When the focus changes screen, Hyprland names the workspace of that screen by its number,
    // which Quickshell does not match with a named workspace: it then takes the screen for one
    // that displays none. Reading the monitors again restores what each one displays.
    Connections {
        target: Hyprland
        function onRawEvent(event) {
            switch (event.name) {
            case "focusedmonv2":
                Hyprland.refreshMonitors();
                break;
            case "openwindow":
            case "closewindow":
            case "movewindowv2":
                Hyprland.refreshToplevels();
                break;
            }
        }
    }
}
