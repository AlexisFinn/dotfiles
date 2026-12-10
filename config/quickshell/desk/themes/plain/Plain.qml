pragma Singleton

import QtQuick
import Quickshell
import qs.core

// The tones of the plain parts, straight from the colour scheme.
Singleton {
    readonly property var scheme: Scheme.colors

    readonly property color background: scheme.background ?? "#10131c"
    readonly property color foreground: scheme.foreground ?? "#d6d8dc"
    readonly property color accent: scheme.color6 ?? "#6fb3e0"
    readonly property color alert: Qt.hsla(0.02, 0.85, 0.68, 1)

    readonly property color pane: Qt.rgba(background.r, background.g, background.b, 0.94)
    readonly property color edge: Qt.rgba(foreground.r, foreground.g, foreground.b, 0.18)
    readonly property color dim: Qt.rgba(foreground.r, foreground.g, foreground.b, 0.62)

    readonly property string font: "Noto Sans"
}
