pragma Singleton

import QtQuick
import Quickshell
import qs.core

// A woodblock print: the blue of the ink leans to the blue of the wallpaper palette; the paper,
// the foam, the ochre of the boats and the vermilion of the seal are fixed.
Singleton {
    id: root

    readonly property var palette: Scheme.colors

    // The palette colour that gives the ink its hue, kept only when it is a blue.
    readonly property color source: palette.color1 ?? "#2f4366"
    readonly property real inkHue: source.hslHue > 0.54 && source.hslHue < 0.7 ? source.hslHue : 0.62

    readonly property color ink: Qt.hsla(inkHue, 0.62, 0.15, 1)
    readonly property color indigo: Qt.hsla(inkHue, 0.6, 0.27, 1)
    readonly property color blue: Qt.hsla(inkHue - 0.02, 0.42, 0.47, 1)
    readonly property color pale: Qt.hsla(inkHue - 0.05, 0.4, 0.74, 1)

    readonly property color paper: Qt.hsla(0.11, 0.6, 0.89, 1)
    readonly property color paperShade: Qt.hsla(0.085, 0.5, 0.76, 1)
    readonly property color foam: Qt.hsla(0.12, 0.6, 0.96, 1)
    readonly property color ochre: Qt.hsla(0.11, 0.5, 0.55, 1)
    readonly property color seal: Qt.hsla(0.012, 0.66, 0.46, 1)
    readonly property color sealDeep: Qt.hsla(0.005, 0.7, 0.34, 1)

    readonly property color text: ink
    readonly property color textDim: Qt.hsla(inkHue, 0.3, 0.36, 1)

    readonly property string labelFont: "P052"
    readonly property string valueFont: "C059"
    readonly property string kanjiFont: "Noto Serif CJK JP"

    readonly property int barHeight: 46
    readonly property int panelHeight: 34

    function faded(color, alpha) {
        return Qt.rgba(color.r, color.g, color.b, alpha);
    }
}
