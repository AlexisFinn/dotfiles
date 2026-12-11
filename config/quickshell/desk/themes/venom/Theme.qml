pragma Singleton

import QtQuick
import Quickshell
import qs.core

// Low poly on black: flat triangular facets with thin dark joints between them, never a
// gradient. The black of the plates and the text follow the wallpaper palette, and the
// turquoise leans to its blue-green; the reds of the throat and the white of the teeth are
// fixed.
Singleton {
    id: root

    readonly property var palette: Scheme.colors

    readonly property color background: palette.background ?? "#010101"
    readonly property color foreground: palette.foreground ?? "#e7e2e1"

    // The palette colour that gives the turquoise its hue, kept only when it is a blue-green.
    readonly property color source: palette.color4 ?? "#2ca4a8"
    readonly property real coolHue: source.hslHue > 0.45 && source.hslHue < 0.56 ? source.hslHue : 0.505

    // The black of the plates, and the joint between two facets.
    readonly property color ink: Qt.hsla(coolHue, 0.35, 0.022, 1)
    readonly property color joint: "#000000"

    // The skull, from its darkest facets to the eye.
    readonly property color petrolDeep: Qt.hsla(coolHue, 0.55, 0.05, 1)
    readonly property color petrol: Qt.hsla(coolHue, 0.5, 0.09, 1)
    readonly property color tealDeep: Qt.hsla(coolHue, 0.52, 0.15, 1)
    readonly property color tealMid: Qt.hsla(coolHue, 0.55, 0.27, 1)
    readonly property color teal: Qt.hsla(coolHue, 0.62, 0.46, 1)
    readonly property color eye: Qt.hsla(coolHue, 0.72, 0.62, 1)
    readonly property color eyePale: Qt.hsla(coolHue, 0.75, 0.78, 1)

    // The throat and the tongue, from dried blood to salmon.
    readonly property color bloodDeep: "#3a0605"
    readonly property color blood: "#640b08"
    readonly property color redDeep: "#8f1712"
    readonly property color red: "#b8271d"
    readonly property color coral: "#e2594b"
    readonly property color salmon: "#f2a698"
    readonly property color alert: "#ff3b2f"

    // The teeth.
    readonly property color bone: "#f6f1ee"
    readonly property color boneShade: "#cbc2c0"
    readonly property color boneDeep: "#8e8684"

    readonly property real textHue: foreground.hslHue >= 0 ? foreground.hslHue : 0.03
    readonly property color text: Qt.hsla(textHue, 0.12, 0.9, 1)
    readonly property color textDim: Qt.hsla(textHue, 0.08, 0.62, 1)

    readonly property string titleFont: "Montserrat"
    readonly property string textFont: "Red Hat Text"

    readonly property int barHeight: 42
    readonly property int panelTop: 6
    readonly property int panelHeight: 30

    // The facets of a plate corner or of a glyph, from the lightest to the darkest, for each
    // family of tones.
    readonly property var families: ({
            teal: [eye, teal, tealMid, tealDeep],
            lit: [eyePale, eye, teal, tealMid],
            red: [coral, red, redDeep, blood],
            bone: [bone, boneShade, boneShade, boneDeep],
            dead: [tealDeep, petrol, petrol, petrolDeep]
        })

    function faded(color, alpha) {
        return Qt.rgba(color.r, color.g, color.b, alpha);
    }
}
