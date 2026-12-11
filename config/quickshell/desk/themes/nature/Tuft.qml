import QtQuick
import "Vine.js" as Vine

// A tuft of slender leaves fanning out from the middle of its bottom side. `lean` turns the
// whole fan, in radians, and `count` is how many leaves it has.
Canvas {
    id: root

    property int count: 9
    property real lean: 0

    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    Connections {
        target: Theme
        function onPaletteChanged() {
            root.requestPaint();
        }
    }

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        const reach = Math.min(width / 2, height) - 6;
        // The leaves at the back are drawn first: the outer ones, which lie the flattest.
        for (let rank = 0; rank < count; rank++) {
            const index = rank % 2 ? count - 1 - (rank - 1) / 2 : rank / 2;
            const across = count > 1 ? index / (count - 1) - 0.5 : 0;
            const angle = -Math.PI / 2 + lean + across * 2.5 + 0.09 * Math.sin(index * 5.3);
            const length = reach * (0.62 + 0.38 * Math.abs(Math.cos(index * 2.1 + 0.4))) * (1 - 0.35 * Math.abs(across));
            const tone = index % 3;
            Vine.leaf(ctx, width / 2 + across * 26, height - 2, angle, length, length / 9, across * 9, tone === 0 ? Theme.leaf : Theme.leafDeep, tone === 2 ? Theme.leafDeep : Theme.leafShade, Theme.stem);
        }
    }
}
