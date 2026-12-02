pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// The greens are those of the `vines` window frame, barely nudged by the wallpaper palette; the
// blossoms, the panels and the text follow the palette.
Singleton {
    id: root

    readonly property var palette: {
        try {
            return JSON.parse(file.text());
        } catch (e) {
            return {};
        }
    }

    readonly property color background: palette.background ?? "#0c121b"
    readonly property color foreground: palette.foreground ?? "#c2c3c6"
    readonly property color accent: palette.color6 ?? "#95d4f1"
    readonly property color bloom: palette.color5 ?? "#c28ed7"

    readonly property real leafHue: 0.31 + (accent.hslHue - 0.31) * 0.15
    readonly property color leaf: Qt.hsla(leafHue, 0.3, 0.6, 1)
    readonly property color leafDeep: Qt.hsla(leafHue + 0.02, 0.3, 0.44, 1)
    readonly property color leafShade: Qt.hsla(leafHue + 0.04, 0.32, 0.32, 1)
    readonly property color stem: Qt.hsla(leafHue - 0.05, 0.26, 0.78, 1)
    readonly property color stemDeep: Qt.hsla(leafHue - 0.02, 0.24, 0.6, 1)

    // Petals: the palette's flower tone, kept pastel.
    readonly property color petal: Qt.hsla(bloom.hslHue, 0.6, 0.84, 1)
    readonly property color petalDeep: Qt.hsla(bloom.hslHue + 0.03, 0.5, 0.66, 1)
    readonly property color heart: Qt.hsla(0.12, 0.7, 0.8, 1)

    readonly property color panel: Qt.rgba(background.r, background.g, background.b, 0.86)
    readonly property color ink: Qt.hsla(background.hslHue, 0.4, 0.04, 1)
    readonly property color text: Qt.hsla(0.11, 0.3, 0.9, 1)
    readonly property color textDim: Qt.hsla(leafHue - 0.03, 0.18, 0.72, 1)

    readonly property color done: palette.claude_done ?? "#88c3a1"
    readonly property color alert: Qt.hsla(0.015, 0.62, 0.66, 1)
    readonly property color alertDeep: Qt.hsla(0.0, 0.55, 0.5, 1)

    readonly property string labelFont: "Comfortaa"
    readonly property string valueFont: "C059"

    readonly property var locale: Qt.locale("fr_FR")

    readonly property int barHeight: 48
    readonly property int panelHeight: 38

    function faded(color, alpha) {
        return Qt.rgba(color.r, color.g, color.b, alpha);
    }

    FileView {
        id: file
        path: Quickshell.env("HOME") + "/.cache/hypr-theme/colors.json"
        blockLoading: true
        watchChanges: true
        onFileChanged: reload()
    }
}
