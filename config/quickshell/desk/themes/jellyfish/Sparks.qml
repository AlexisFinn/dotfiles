import QtQuick
import "Jelly.js" as Jelly

// Motes of light that escape from the two sides of the box: they drift outwards and upwards as
// `spent` goes from 0 to 1, fading on the way. Nothing shows at either end.
Item {
    id: sparks

    property real spent: 0
    property int count: 22

    visible: spent > 0 && spent < 1

    Repeater {
        model: sparks.visible ? sparks.count : 0

        Rectangle {
            required property int index
            readonly property real seed: index * 4.7 + 3
            readonly property bool onRight: index % 2 === 1
            readonly property real size: 2.5 + 3.5 * Jelly.noise(seed)
            readonly property real from: 0.3 + 0.7 * Jelly.noise(seed + 1)
            readonly property real reach: 30 + 70 * Jelly.noise(seed + 2)
            readonly property real lift: 10 + 60 * Jelly.noise(seed + 3)

            width: size
            height: size
            radius: size / 2
            color: Theme.spectrumAt(0.2 + 0.8 * from)
            x: (onRight ? sparks.width + reach * sparks.spent : -reach * sparks.spent) - size / 2
            y: sparks.height * from - lift * sparks.spent
            opacity: 1 - sparks.spent
        }
    }
}
