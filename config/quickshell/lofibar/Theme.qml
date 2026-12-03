pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// A desk by the window at night: panes, text and the lavender of the dusk follow the wallpaper
// palette; the warm tones (bulbs, flames, wax, fur) are fixed.
Singleton {
    id: root

    readonly property var palette: {
        try {
            return JSON.parse(file.text());
        } catch (e) {
            return {};
        }
    }

    readonly property color background: palette.background ?? "#0e0917"
    readonly property color foreground: palette.foreground ?? "#c2c1c5"
    readonly property color accent: palette.color6 ?? "#ae94bd"

    readonly property real duskHue: accent.hslHue
    readonly property color dusk: Qt.hsla(duskHue, 0.5, 0.8, 1)
    readonly property color duskDeep: Qt.hsla(duskHue, 0.3, 0.56, 1)
    readonly property color duskShade: Qt.hsla(duskHue, 0.26, 0.34, 1)

    readonly property color glow: Qt.hsla(0.045, 0.82, 0.76, 1)
    readonly property color glowDeep: Qt.hsla(0.025, 0.6, 0.6, 1)
    readonly property color unlit: Qt.hsla(duskHue, 0.16, 0.46, 1)
    readonly property color unlitDeep: Qt.hsla(duskHue, 0.18, 0.3, 1)
    readonly property color wire: Qt.hsla(duskHue, 0.3, 0.86, 0.75)

    readonly property color wax: Qt.hsla(0.1, 0.5, 0.88, 1)
    readonly property color waxShade: Qt.hsla(0.07, 0.3, 0.7, 1)
    readonly property color flame: Qt.hsla(0.1, 0.95, 0.7, 1)
    readonly property color flameCore: Qt.hsla(0.14, 1, 0.9, 1)
    readonly property color fur: Qt.hsla(0.035, 0.3, 0.27, 1)
    readonly property color furLight: Qt.hsla(0.05, 0.42, 0.46, 1)

    readonly property color panel: Qt.rgba(background.r, background.g, background.b, 0.86)
    readonly property color screen: Qt.hsla(background.hslHue, 0.45, 0.045, 1)
    readonly property color lid: Qt.hsla(duskHue, 0.2, 0.2, 1)
    readonly property color lidLight: Qt.hsla(duskHue, 0.22, 0.31, 1)
    readonly property color text: Qt.hsla(duskHue, 0.35, 0.93, 1)
    readonly property color textDim: Qt.hsla(duskHue, 0.2, 0.72, 1)

    readonly property color done: palette.claude_done ?? "#8bc18b"
    readonly property color alert: Qt.hsla(0.985, 0.8, 0.66, 1)
    readonly property color alertDeep: Qt.hsla(0.97, 0.65, 0.48, 1)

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
