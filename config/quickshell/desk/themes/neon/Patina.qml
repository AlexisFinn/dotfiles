import QtQuick
import "Neon.js" as Neon

// The wear of a large casing, laid over it: hatching, rust under its top edge and rivets.
// `seed` sets where they fall.
Canvas {
    id: patina

    property real seed: 1

    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    Connections {
        target: Theme
        function onPaletteChanged() {
            patina.requestPaint();
        }
    }

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        Neon.patina(ctx, width, height, seed, Theme.metalLight, Theme.rust);
    }
}
