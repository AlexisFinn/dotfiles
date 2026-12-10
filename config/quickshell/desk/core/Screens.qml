pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland

// Where the shell shows itself.
Singleton {
    // DESK_PREVIEW=<screen name> shows the shell on that screen only, the bar laid over its
    // bottom edge without reserving space, and leaves the keyboard alone.
    readonly property string previewName: Quickshell.env("DESK_PREVIEW") ?? ""
    readonly property bool preview: previewName !== ""

    // The screens that get a bar, a wallpaper and the notifications.
    readonly property var all: Quickshell.screens.filter(screen => !preview || screen.name === previewName)

    // The screen of what opens on demand: the one that has the focus.
    readonly property var focused: Quickshell.screens.find(screen => screen.name === (preview ? previewName : Hyprland.focusedMonitor?.name)) ?? Quickshell.screens[0]
}
