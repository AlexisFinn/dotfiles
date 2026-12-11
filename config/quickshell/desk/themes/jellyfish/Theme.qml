pragma Singleton

import QtQuick
import Quickshell
import qs.core

// An astronaut holding a jellyfish of light: the slate of the suit follows the hue of the
// wallpaper palette and the dim text its foreground; the cream of the outlines and the colours
// of the jellyfish, from green through yellow, orange and pink to magenta, are fixed.
Singleton {
    id: root

    readonly property var palette: Scheme.colors

    readonly property color background: palette.background ?? "#111b28"
    readonly property color foreground: palette.foreground ?? "#c3c6c9"

    // A grey background has no hue: the suit then takes the blue of slate.
    readonly property real suitHue: background.hslSaturation > 0.04 && background.hslHue >= 0 ? background.hslHue : 0.6
    readonly property real suitTint: Math.min(background.hslSaturation, 0.24)

    readonly property color suit: Qt.hsla(suitHue, suitTint * 0.8, 0.2, 0.97)
    readonly property color suitLight: Qt.hsla(suitHue, suitTint * 0.7, 0.34, 1)
    readonly property color suitShade: Qt.hsla(suitHue, suitTint, 0.11, 1)
    readonly property color hollow: Qt.hsla(suitHue, suitTint * 1.3, 0.065, 1)

    readonly property color cream: "#efe6cb"
    readonly property color text: cream
    readonly property color textDim: Qt.hsla(foreground.hslHue >= 0 ? foreground.hslHue : suitHue, 0.12, 0.68, 1)

    readonly property color green: "#3fe38a"
    readonly property color yellow: "#f1e44c"
    readonly property color orange: "#ff9c47"
    readonly property color pink: "#ff5b8d"
    readonly property color magenta: "#cf4df2"

    // The colours of the jellyfish in order, from its crown to the tips of its tentacles.
    readonly property var spectrum: [green, yellow, orange, pink, magenta]
    readonly property var alertTones: [Qt.lighter(alert, 1.25), alert, alertDeep]
    readonly property var doneTones: [Qt.lighter(done, 1.2), done]
    readonly property var creamTones: [cream, cream]

    readonly property color done: palette.claude_done ?? "#82c982"
    readonly property color alert: Qt.hsla(0.0, 0.9, 0.64, 1)
    readonly property color alertDeep: Qt.hsla(0.985, 0.75, 0.45, 1)

    readonly property string labelFont: "Red Hat Text"
    readonly property string valueFont: "JetBrainsMono Nerd Font"

    readonly property int barHeight: 44
    readonly property int panelTop: 6
    readonly property int panelHeight: 32

    function faded(color, alpha) {
        return Qt.rgba(color.r, color.g, color.b, alpha);
    }

    // The colour of the jellyfish `along` its length, from 0 at the crown to 1 at the tips.
    function spectrumAt(along) {
        const place = Math.max(0, Math.min(1, along)) * (spectrum.length - 1);
        const index = Math.min(Math.floor(place), spectrum.length - 2);
        const from = spectrum[index];
        const to = spectrum[index + 1];
        const mix = place - index;
        return Qt.rgba(from.r + (to.r - from.r) * mix, from.g + (to.g - from.g) * mix, from.b + (to.b - from.b) * mix, 1);
    }
}
