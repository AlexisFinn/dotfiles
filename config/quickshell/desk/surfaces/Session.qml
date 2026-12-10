import QtQuick
import Quickshell
import qs.core
import qs.services.clipboard

// What a session needs from a single program: the wallpaper, the notifications and their
// history, the on-screen display, the polkit agent and the history of the clipboard. Built
// only when this shell is the one that provides them.
LazyLoader {
    active: Settings.standalone

    Scope {
        WallpaperSurface {}
        NotificationPopups {}
        HistoryPanel {}
        OsdSurface {}
        PolkitSurface {}

        Binding {
            target: Clipboard
            property: "watching"
            value: true
        }
    }
}
