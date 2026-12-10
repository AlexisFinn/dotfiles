pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// The colours generated from the wallpaper, as found in ~/.cache/hypr-theme/colors.json. A theme
// derives its own tones from `colors` and follows it when the file changes.
Singleton {
    readonly property var colors: {
        try {
            return JSON.parse(file.text());
        } catch (e) {
            return {};
        }
    }

    FileView {
        id: file
        path: Quickshell.env("HOME") + "/.cache/hypr-theme/colors.json"
        blockLoading: true
        watchChanges: true
        onFileChanged: reload()
    }
}
