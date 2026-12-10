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

    // When the focus changes screen, Hyprland names the workspace of that screen by its number,
    // which Quickshell does not match with a named workspace: it then takes the screen for one
    // that displays none. Reading the monitors again restores what each one displays.
    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name === "focusedmonv2")
                Hyprland.refreshMonitors();
        }
    }
}
