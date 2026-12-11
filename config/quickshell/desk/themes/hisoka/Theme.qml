pragma Singleton

import QtQuick
import Quickshell
import qs.core

// A magician's deck in a dungeon at night: the dark of the panes follows the wallpaper palette;
// the cream of the cards, the red of the suits, the pink of the gum and the colours of the
// star and of the tear are fixed.
Singleton {
    id: root

    readonly property var palette: Scheme.colors

    readonly property color background: palette.background ?? "#0a1420"
    readonly property real nightHue: background.hslHue

    readonly property color night: Qt.hsla(nightHue, 0.5, 0.07, 1)
    readonly property color panel: Qt.hsla(nightHue, 0.5, 0.07, 0.9)
    readonly property color stone: Qt.hsla(nightHue, 0.35, 0.2, 1)

    readonly property color card: Qt.hsla(0.1, 0.45, 0.93, 1)
    readonly property color cardShade: Qt.hsla(0.09, 0.3, 0.8, 1)
    readonly property color ink: Qt.hsla(0.7, 0.4, 0.13, 1)
    readonly property color inkDim: Qt.hsla(0.7, 0.16, 0.4, 1)
    readonly property color red: Qt.hsla(0.965, 0.72, 0.47, 1)

    readonly property color gum: Qt.hsla(0.895, 0.82, 0.68, 1)
    readonly property color gumLight: Qt.hsla(0.9, 0.95, 0.84, 1)
    readonly property color gumDeep: Qt.hsla(0.87, 0.62, 0.46, 1)
    readonly property color back: Qt.hsla(0.8, 0.42, 0.22, 1)
    readonly property color backLight: Qt.hsla(0.84, 0.45, 0.4, 1)

    readonly property color star: gum
    readonly property color tear: Qt.hsla(0.5, 0.7, 0.62, 1)
    readonly property color gold: Qt.hsla(0.14, 0.85, 0.62, 1)

    readonly property color text: Qt.hsla(0.9, 0.35, 0.94, 1)
    readonly property color textDim: Qt.hsla(nightHue, 0.22, 0.7, 1)

    readonly property string labelFont: "Montserrat"
    readonly property string valueFont: "C059"
    readonly property string suitFont: "DejaVu Sans"

    readonly property int barHeight: 46
    readonly property int panelHeight: 36

    readonly property var suits: ["♠", "♥", "♦", "♣"]

    function suit(index: int): string {
        return suits[((index % 4) + 4) % 4];
    }

    // Hearts and diamonds are printed in red, spades and clubs in ink.
    function suitColor(index: int): color {
        const which = ((index % 4) + 4) % 4;
        return which === 1 || which === 2 ? red : ink;
    }

    function faded(color, alpha) {
        return Qt.rgba(color.r, color.g, color.b, alpha);
    }
}
