pragma Singleton

import QtQuick
import Quickshell
import qs.core

// Neon signs in a dark alley: the metal of the casings and the text follow the wallpaper
// palette, and the cyan of the counterpoint leans to its teal; the orange, the amber, the pink
// and the red of the tubes are fixed.
Singleton {
    id: root

    readonly property var palette: Scheme.colors

    readonly property color background: palette.background ?? "#0b0c09"
    readonly property color foreground: palette.foreground ?? "#dc9e82"

    // The palette colour that gives the cyan its hue, kept only when it is a blue-green.
    readonly property color source: palette.color4 ?? "#19484d"
    readonly property real coolHue: source.hslHue > 0.44 && source.hslHue < 0.6 ? source.hslHue : 0.5

    // A grey background has no hue: the metal then takes a warm one.
    readonly property real metalHue: background.hslSaturation > 0.04 && background.hslHue >= 0 ? background.hslHue : 0.07
    readonly property real metalTint: Math.min(background.hslSaturation, 0.3)

    readonly property color metal: Qt.hsla(metalHue, metalTint, 0.075, 0.96)
    readonly property color metalLight: Qt.hsla(metalHue, metalTint * 0.8, 0.25, 1)
    readonly property color metalDeep: Qt.hsla(metalHue, metalTint, 0.035, 1)
    readonly property color rust: Qt.hsla(0.045, 0.55, 0.2, 1)
    readonly property color verdigris: Qt.hsla(0.43, 0.42, 0.13, 1)
    readonly property color verdigrisLight: Qt.hsla(0.43, 0.35, 0.3, 1)
    readonly property color cable: Qt.hsla(metalHue, metalTint * 0.6, 0.3, 1)

    // The tubes. A dead one is the grey glass of a tube without current.
    readonly property color ember: Qt.hsla(0.04, 1, 0.57, 1)
    readonly property color amber: Qt.hsla(0.118, 1, 0.6, 1)
    readonly property color cyan: Qt.hsla(coolHue, 0.85, 0.62, 1)
    readonly property color rose: Qt.hsla(0.93, 0.95, 0.7, 1)
    readonly property color alert: Qt.hsla(0.995, 1, 0.55, 1)
    readonly property color dead: Qt.hsla(metalHue, metalTint * 0.4, 0.34, 1)

    readonly property real textHue: foreground.hslHue >= 0 ? foreground.hslHue : 0.06
    readonly property color text: Qt.hsla(textHue, 0.3, 0.92, 1)
    readonly property color textDim: Qt.hsla(textHue, 0.2, 0.68, 1)

    readonly property string tubeFont: "Comfortaa"
    readonly property string textFont: "Red Hat Text"

    readonly property int barHeight: 48
    // Where the cable of the bar runs, and the signs that hang from it.
    readonly property int cableLevel: 5
    readonly property int panelTop: 13
    readonly property int panelHeight: 32

    function faded(color, alpha) {
        return Qt.rgba(color.r, color.g, color.b, alpha);
    }

    // The white-hot heart of a lit tube of this colour.
    function hot(color) {
        return Qt.rgba(color.r + (1 - color.r) * 0.6, color.g + (1 - color.g) * 0.6, color.b + (1 - color.b) * 0.6, 1);
    }

    // A tube of this colour with little current: its colour shows, without light.
    function low(color) {
        return Qt.hsla(color.hslHue, color.hslSaturation * 0.75, 0.4, 1);
    }
}
