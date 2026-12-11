import QtQuick
import "Vine.js" as Vine

// A broad leaf standing on its base, which is the middle of its bottom side. `fill` and `light`
// are the tones of its two halves, `rim` its edge, `vein` its veins, of which it has `veins` on
// each side.
Canvas {
    id: root

    property color fill: Theme.leafShade
    property color light: Theme.leafDeep
    property color rim: Theme.ink
    property color vein: Theme.faded(Theme.leaf, 0.5)
    property int veins: 5

    // The room kept around the leaf for its rim and its shadow.
    readonly property int pad: 8

    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    onFillChanged: requestPaint()
    onLightChanged: requestPaint()
    onRimChanged: requestPaint()
    onVeinChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        Vine.blade(ctx, pad, pad, width - 2 * pad, height - 2 * pad, {
            fill,
            light,
            rim,
            vein,
            veins
        });
    }
}
