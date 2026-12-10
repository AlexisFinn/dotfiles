pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// What the user chose, kept across sessions in the state directory of the shell.
Singleton {
    // The name of the chosen theme; empty until one is chosen.
    property alias theme: stored.theme

    // Whether this shell provides what a single program provides in a session: the wallpaper,
    // the notifications, the on-screen display and the polkit agent. Off while another shell
    // does.
    readonly property bool standalone: stored.standalone

    FileView {
        path: Quickshell.statePath("settings.json")
        blockLoading: true
        printErrors: false
        watchChanges: true
        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()

        JsonAdapter {
            id: stored
            property string theme: ""
            property bool standalone: false
        }
    }
}
