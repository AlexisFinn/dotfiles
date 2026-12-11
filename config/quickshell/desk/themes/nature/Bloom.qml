import QtQuick
import "Vine.js" as Vine

// A wide open flower of the meadow, `radius` across from its heart, turned by `turn` radians.
Canvas {
    id: root

    property real radius: 30
    property real turn: 0

    width: 2 * radius + 8
    height: width

    onRadiusChanged: requestPaint()

    Connections {
        target: Theme
        function onPaletteChanged() {
            root.requestPaint();
        }
    }

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        Vine.hibiscus(ctx, width / 2, height / 2, radius, turn, {
            petal: Theme.petal,
            deep: Theme.petalDeep,
            throat: Theme.throat,
            heart: Theme.heart,
            ink: Theme.ink
        });
    }
}
