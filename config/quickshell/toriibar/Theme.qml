pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// A shrine gate under the snow: panes, text and the ice of the mist follow the wallpaper
// palette; the crimson of the blossom is fixed.
Singleton {
    id: root

    readonly property var palette: {
        try {
            return JSON.parse(file.text());
        } catch (e) {
            return {};
        }
    }

    readonly property color background: palette.background ?? "#080d13"
    readonly property color foreground: palette.foreground ?? "#c1c2c4"
    readonly property color accent: palette.color6 ?? "#93c1d8"

    readonly property real iceHue: accent.hslHue
    readonly property color ice: Qt.hsla(iceHue, 0.45, 0.82, 1)
    readonly property color iceDeep: Qt.hsla(iceHue, 0.3, 0.56, 1)
    readonly property color iceShade: Qt.hsla(iceHue, 0.25, 0.32, 1)

    readonly property color snow: Qt.hsla(iceHue, 0.4, 0.96, 1)
    readonly property color snowShade: Qt.hsla(iceHue, 0.38, 0.74, 1)
    readonly property color bark: Qt.hsla(iceHue, 0.22, 0.86, 1)
    readonly property color barkShade: Qt.hsla(iceHue, 0.3, 0.12, 0.55)

    readonly property color timber: Qt.hsla(iceHue, 0.22, 0.17, 1)
    readonly property color timberLight: Qt.hsla(iceHue, 0.24, 0.4, 1)
    readonly property color timberDeep: Qt.hsla(iceHue, 0.3, 0.08, 1)

    readonly property color crimson: Qt.hsla(0.975, 0.66, 0.56, 1)
    readonly property color crimsonDeep: Qt.hsla(0.965, 0.58, 0.36, 1)
    readonly property color blush: Qt.hsla(0.972, 0.82, 0.79, 1)

    readonly property color panel: Qt.rgba(background.r, background.g, background.b, 0.86)
    readonly property color pane: Qt.hsla(background.hslHue, 0.4, 0.05, 0.93)
    readonly property color text: Qt.hsla(iceHue, 0.3, 0.94, 1)
    readonly property color textDim: Qt.hsla(iceHue, 0.18, 0.72, 1)

    readonly property color done: palette.claude_done ?? "#8bc18b"
    readonly property color alert: Qt.hsla(0.02, 0.9, 0.66, 1)
    readonly property color alertDeep: Qt.hsla(0.0, 0.7, 0.46, 1)

    readonly property string labelFont: "Noto Serif"
    readonly property string valueFont: "C059"

    readonly property var locale: Qt.locale("fr_FR")

    readonly property int barHeight: 48
    readonly property int panelTop: 11
    readonly property int panelHeight: 36

    readonly property var blossom: ({
            deep: crimsonDeep,
            mid: crimson,
            pale: blush
        })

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
