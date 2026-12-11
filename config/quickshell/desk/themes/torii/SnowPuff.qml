import QtQuick
import "Torii.js" as Torii

// Snow knocked off a beam: flakes that leap from along the top edge of the box, spread and fall
// as `spent` goes from 0 to 1, fading on the way. Nothing shows at either end.
Item {
    id: puff

    property real spent: 0
    property int count: 18

    visible: spent > 0 && spent < 1

    Repeater {
        model: puff.visible ? puff.count : 0

        Rectangle {
            required property int index
            readonly property real seed: index * 5.31 + 2
            readonly property real size: 2.5 + 4 * Torii.noise(seed)
            readonly property real from: puff.width * (index + Torii.noise(seed + 1)) / puff.count
            readonly property real drift: (from / puff.width - 0.5) * 70 + 30 * (Torii.noise(seed + 2) - 0.5)
            readonly property real leap: 30 + 50 * Torii.noise(seed + 3)

            width: size
            height: size
            radius: size / 2
            color: Theme.snow
            x: from + drift * puff.spent
            y: -leap * puff.spent + (leap + puff.height) * puff.spent * puff.spent
            opacity: 0.9 * (1 - puff.spent)
        }
    }
}
