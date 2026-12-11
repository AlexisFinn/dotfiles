pragma Singleton

import QtQuick
import Quickshell
import qs.core

// The greens are those of the `vines` window frame, barely nudged by the wallpaper palette; the
// blossoms, the panels and the text follow the palette.
Singleton {
    id: root

    readonly property var palette: Scheme.colors

    readonly property color background: palette.background ?? "#0c121b"
    readonly property color foreground: palette.foreground ?? "#c2c3c6"
    readonly property color accent: palette.color6 ?? "#95d4f1"

    // The flower tone: the palette colour nearest to pink, if one is near enough, else the
    // fifth one.
    readonly property color bloom: {
        const pink = 0.88;
        const away = color => Math.abs(((Qt.color(color).hslHue - pink + 1.5) % 1) - 0.5);
        const tones = [1, 2, 3, 4, 5, 6].map(index => palette["color" + index]).filter(tone => tone && Qt.color(tone).hslSaturation > 0.2);
        tones.sort((a, b) => away(a) - away(b));
        return tones.length > 0 && away(tones[0]) < 0.14 ? tones[0] : palette.color5 ?? "#c28ed7";
    }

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
    readonly property color throat: Qt.hsla(bloom.hslHue + 0.1, 0.62, 0.46, 1)

    // The great leaf of the launcher: dark enough to be read on.
    readonly property color blade: Qt.hsla(leafHue + 0.06, 0.42, 0.085, 0.97)
    readonly property color bladeLight: Qt.hsla(leafHue + 0.05, 0.4, 0.115, 0.97)

    readonly property color panel: Qt.rgba(background.r, background.g, background.b, 0.86)
    readonly property color ink: Qt.hsla(background.hslHue, 0.4, 0.04, 1)
    readonly property color text: Qt.hsla(0.11, 0.3, 0.9, 1)
    readonly property color textDim: Qt.hsla(leafHue - 0.03, 0.18, 0.72, 1)

    readonly property color done: palette.claude_done ?? "#88c3a1"
    readonly property color alert: Qt.hsla(0.015, 0.62, 0.66, 1)
    readonly property color alertDeep: Qt.hsla(0.0, 0.55, 0.5, 1)

    readonly property string labelFont: "Comfortaa"
    readonly property string valueFont: "C059"

    readonly property int barHeight: 48
    readonly property int panelHeight: 38

    function faded(color, alpha) {
        return Qt.rgba(color.r, color.g, color.b, alpha);
    }
}
