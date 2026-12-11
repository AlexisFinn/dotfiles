pragma Singleton

import QtQuick
import Quickshell
import qs.core

// An enchanted glade at night: the cold light of the runes follows the accent of the wallpaper
// palette and the stone its background; the moss, the foliage, the timber, the earth, the gold
// of the eaves and the lamplight of the cottage are fixed.
Singleton {
    id: root

    readonly property var palette: Scheme.colors

    readonly property color background: palette.background ?? "#090c15"
    readonly property color foreground: palette.foreground ?? "#c1c2c4"
    readonly property color accent: palette.color6 ?? "#45abe1"

    readonly property real runeHue: accent.hslHue
    readonly property color rune: Qt.hsla(runeHue, 0.92, 0.7, 1)
    readonly property color runeCore: Qt.hsla(runeHue, 1, 0.92, 1)
    readonly property color runeDeep: Qt.hsla(runeHue, 0.7, 0.42, 1)

    readonly property real stoneHue: background.hslHue
    readonly property color stone: Qt.hsla(stoneHue, 0.26, 0.15, 1)
    readonly property color stoneLight: Qt.hsla(stoneHue, 0.24, 0.42, 1)
    readonly property color stoneDeep: Qt.hsla(stoneHue, 0.34, 0.07, 1)

    readonly property color moss: Qt.hsla(0.34, 0.4, 0.28, 1)
    readonly property color mossDeep: Qt.hsla(0.41, 0.42, 0.14, 1)
    readonly property color mossLight: Qt.hsla(0.26, 0.48, 0.46, 1)

    readonly property color wood: Qt.hsla(0.74, 0.16, 0.3, 1)
    readonly property color woodLight: Qt.hsla(0.7, 0.24, 0.58, 1)
    readonly property color woodDeep: Qt.hsla(0.72, 0.28, 0.13, 1)
    readonly property color bark: Qt.hsla(0.73, 0.2, 0.22, 1)

    readonly property color tile: Qt.hsla(0.69, 0.32, 0.4, 1)
    readonly property color tileDeep: Qt.hsla(0.7, 0.36, 0.2, 1)
    readonly property color board: Qt.hsla(0.72, 0.2, 0.7, 1)
    readonly property color gold: Qt.hsla(0.115, 0.62, 0.66, 1)

    readonly property color leaf: Qt.hsla(0.63, 0.36, 0.19, 1)
    readonly property color leafDeep: Qt.hsla(0.66, 0.44, 0.09, 1)
    readonly property color leafLight: Qt.hsla(0.6, 0.36, 0.27, 1)
    readonly property color bloom: Qt.hsla(0.83, 0.24, 0.29, 1)

    readonly property color earth: Qt.hsla(0.06, 0.26, 0.1, 1)
    readonly property color earthLight: Qt.hsla(0.07, 0.26, 0.2, 1)

    readonly property color lamp: Qt.hsla(0.085, 0.95, 0.6, 1)
    readonly property color lampCore: Qt.hsla(0.12, 1, 0.84, 1)
    readonly property color petal: Qt.hsla(0.97, 0.6, 0.6, 1)
    readonly property color petalPale: Qt.hsla(0.8, 0.45, 0.7, 1)

    readonly property color panel: Qt.rgba(background.r, background.g, background.b, 0.86)
    readonly property color text: Qt.hsla(runeHue, 0.3, 0.93, 1)
    readonly property color textDim: Qt.hsla(runeHue, 0.2, 0.7, 1)

    readonly property color done: palette.claude_done ?? "#8bc18b"
    readonly property color alert: Qt.hsla(0.02, 0.95, 0.66, 1)
    readonly property color alertDeep: Qt.hsla(0.0, 0.75, 0.42, 1)

    readonly property string labelFont: "Noto Serif"
    readonly property string valueFont: "C059"

    readonly property int barHeight: 48
    readonly property int panelTop: 11
    readonly property int panelHeight: 36

    readonly property color moonlit: Qt.hsla(stoneHue, 0.32, 0.6, 1)

    readonly property var stoneTones: ({
            base: stone,
            light: stoneLight,
            deep: stoneDeep
        })
    readonly property var mossTones: ({
            deep: mossDeep,
            mid: moss,
            light: mossLight
        })
    readonly property var grassTones: ({
            deep: mossDeep,
            mid: Qt.hsla(0.39, 0.4, 0.21, 1),
            light: moss
        })
    readonly property var runeTones: ({
            deep: runeDeep,
            mid: rune,
            core: runeCore
        })
    readonly property var alertTones: ({
            deep: alertDeep,
            mid: alert,
            core: Qt.lighter(alert, 1.35)
        })
    readonly property var doneTones: ({
            deep: Qt.darker(done, 1.8),
            mid: done,
            core: Qt.lighter(done, 1.35)
        })

    function faded(color, alpha) {
        return Qt.rgba(color.r, color.g, color.b, alpha);
    }
}
