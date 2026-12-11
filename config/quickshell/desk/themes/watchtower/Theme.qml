pragma Singleton

import QtQuick
import Quickshell
import qs.core

// A fire lookout at night, drawn in flat planes like a poster: the blues, violets and magentas
// of the ranges and the warm yellow of a lit window are fixed; the text and the cyan of the
// horizon follow the wallpaper palette.
Singleton {
    id: root

    readonly property var palette: Scheme.colors

    readonly property color background: palette.background ?? "#080712"
    readonly property color foreground: palette.foreground ?? "#c1c1c3"
    readonly property color accent: palette.color6 ?? "#7bd9fa"

    // The night keeps the hue of a blue background and the horizon that of a cyan accent;
    // any other palette leaves them as the wallpaper of the lookout has them.
    readonly property real nightHue: background.hslHue > 0.58 && background.hslHue < 0.76 ? background.hslHue : 0.655
    readonly property real horizonHue: accent.hslHue > 0.47 && accent.hslHue < 0.6 ? accent.hslHue : 0.535

    readonly property color night: Qt.hsla(nightHue, 0.56, 0.075, 1)
    readonly property color wall: Qt.hsla(nightHue, 0.5, 0.125, 1)
    readonly property color glass: Qt.hsla(nightHue, 0.5, 0.185, 1)
    readonly property color rim: Qt.hsla(nightHue + 0.04, 0.42, 0.38, 1)
    readonly property color horizon: Qt.hsla(horizonHue, 0.9, 0.64, 1)

    // The ranges, from the far one against the sky to the dark wood in front.
    readonly property color rangeFar: "#4274cf"
    readonly property color rangeBlue: "#343f9f"
    readonly property color rangeViolet: "#56308f"
    readonly property color rangeMagenta: "#6b2267"
    readonly property color rangePlum: "#2f1447"

    readonly property color glow: "#ffc23a"
    readonly property color glowDeep: "#ee8a1f"
    readonly property color glowPale: "#ffe6a3"
    // A pane with a lamp on somewhere behind it.
    readonly property color lamplit: mixed(night, glowDeep, 0.15)
    readonly property color ember: "#f4522c"
    readonly property color emberDeep: "#a3271d"
    readonly property color moon: "#f3f7ff"

    readonly property color timber: "#2a1a40"
    readonly property color timberLight: "#4b3670"

    readonly property color text: mixed(foreground, "#e9efff", 0.6)
    readonly property color textDim: Qt.hsla(nightHue, 0.4, 0.72, 1)
    readonly property color done: palette.claude_done ?? "#8bc18b"

    // The sectors of a fire danger dial, from low to extreme.
    readonly property var danger: [horizon, "#6f8ef0", "#9c63d9", "#d2499b", ember]

    readonly property string labelFont: "Montserrat"
    readonly property string valueFont: "Red Hat Display"

    readonly property int barHeight: 48
    readonly property int panelTop: 9
    readonly property int panelHeight: 30

    function faded(color, alpha) {
        return Qt.rgba(color.r, color.g, color.b, alpha);
    }

    function mixed(from, to, amount) {
        const a = Qt.color(from);
        const b = Qt.color(to);
        return Qt.rgba(a.r + (b.r - a.r) * amount, a.g + (b.g - a.g) * amount, a.b + (b.b - a.b) * amount, 1);
    }
}
