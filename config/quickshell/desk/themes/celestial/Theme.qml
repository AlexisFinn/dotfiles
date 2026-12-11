pragma Singleton

import QtQuick
import Quickshell
import qs.core

// A star chart engraved in gold on night blue: the night and the text follow the wallpaper
// palette; the patinated gold of the engraving, the ivory of the eyes of the cat and the
// grey-brown of its fur are fixed.
Singleton {
    id: root

    readonly property var palette: Scheme.colors

    readonly property color background: palette.background ?? "#090e16"
    readonly property color foreground: palette.foreground ?? "#c1c2c4"
    readonly property color accent: palette.color6 ?? "#837b68"

    // A background without any colour has no hue to follow.
    readonly property real nightHue: background.hslSaturation > 0.05 ? background.hslHue : 0.61
    readonly property color night: Qt.hsla(nightHue, 0.44, 0.07, 1)
    readonly property color nightDeep: Qt.hsla(nightHue, 0.5, 0.04, 1)
    readonly property color nightLight: Qt.hsla(nightHue, 0.34, 0.15, 1)

    readonly property color gold: Qt.hsla(0.118, 0.44, 0.68, 1)
    readonly property color goldPale: Qt.hsla(0.128, 0.62, 0.85, 1)
    readonly property color goldDeep: Qt.hsla(0.108, 0.3, 0.4, 1)
    readonly property color ivory: "#f0ead6"

    readonly property var fur: ({
            deep: "#39332a",
            mid: "#5f574a",
            light: "#766d5b",
            pale: "#91876f"
        })

    readonly property color panel: faded(night, 0.9)
    readonly property color sheet: faded(night, 0.965)
    readonly property color text: Qt.hsla(Math.max(foreground.hslHue, 0), Math.min(foreground.hslSaturation, 0.25), 0.91, 1)
    readonly property color textDim: Qt.hsla(Math.max(accent.hslHue, 0), Math.min(accent.hslSaturation, 0.22), 0.68, 1)

    readonly property color done: palette.claude_done ?? "#8bc18b"
    readonly property color alert: Qt.hsla(0.025, 0.82, 0.67, 1)
    readonly property color alertDeep: Qt.hsla(0.01, 0.6, 0.42, 1)

    readonly property string font: "Montserrat"

    readonly property int barHeight: 46
    readonly property int panelTop: 5
    readonly property int panelHeight: 38

    function faded(color, alpha) {
        return Qt.rgba(color.r, color.g, color.b, alpha);
    }
}
