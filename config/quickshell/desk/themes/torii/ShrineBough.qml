import QtQuick
import "Torii.js" as Torii

// A bough in blossom that reaches in from the top right corner of its box and hangs down its
// right side, shedding petals as far as the bottom. Snow lies along the top of its two limbs.
// The drawing spills `bleed` out of the top and of the right of the box.
Canvas {
    id: bough

    property int bleed: 40

    // The box of the bough, which the canvas overflows.
    property real reach: 300
    property real drop: 400

    width: reach + bleed
    height: drop + bleed

    onHeightChanged: requestPaint()

    Connections {
        target: Theme
        function onPaletteChanged() {
            bough.requestPaint();
        }
    }

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        ctx.translate(0, bleed);
        const tones = Theme.blossom;
        const right = reach;
        const along = [[right + 8, 2], [right - 34, 18], [right - 92, 10], [right - 150, 22], [right - 206, 12], [right - 250, 20]];
        const down = [[right - 34, 18], [right - 14, 56], [right - 27, 104], [right - 10, 150], [right - 22, 196]];
        const twigs = [[[right - 92, 10], [right - 112, 28], [right - 134, 34]], [[right - 150, 22], [right - 172, 6], [right - 196, -2]], [[right - 206, 12], [right - 226, 30]], [[right - 14, 56], [right - 44, 70], [right - 58, 88]], [[right - 27, 104], [right - 4, 116]], [[right - 10, 150], [right - 40, 160]]];
        const snowed = (points, lift) => points.map(([x, y]) => [x - 0.5, y - lift]);
        Torii.bough(ctx, along, 8, 3, Theme.timberLight, Theme.barkShade);
        Torii.bough(ctx, snowed(along.slice(0, 5), 2.2), 3.4, 1.2, Theme.snow, Theme.faded(Theme.snow, 0));
        Torii.bough(ctx, down, 5.5, 2.2, Theme.timberLight, Theme.barkShade);
        Torii.bough(ctx, snowed(down, 0).map(([x, y]) => [x - 1.6, y - 0.6]), 2.2, 1, Theme.snow, Theme.faded(Theme.snow, 0));
        for (const twig of twigs)
            Torii.bough(ctx, twig, 1.8, 1.1, Theme.bark, Theme.barkShade);
        const blooms = [[right - 250, 20, 14], [right - 226, 30, 9], [right - 196, 1, 11], [right - 172, 8, 8], [right - 134, 34, 12], [right - 112, 27, 7], [right - 64, 3, 11], [right - 20, 36, 9], [right - 58, 88, 13], [right - 44, 70, 8], [right - 5, 116, 10], [right - 40, 160, 11], [right - 22, 196, 14], [right - 8, 176, 8], [right - 232, 6, 7], [right - 30, 128, 7], [right - 76, 98, 6]];
        blooms.forEach(([x, y, size], index) => Torii.cluster(ctx, x, y, size, index * 3.7 + 2, tones));
        for (let index = 0; index < 12; index++) {
            const x = right - 54 + 50 * Torii.noise(index * 1.9 + 1);
            const y = 226 + (drop - 240) * Torii.noise(index * 3.3 + 2);
            Torii.dab(ctx, x, y, 6, 3, Torii.noise(index + 5) * 3, index % 3 ? tones.mid : tones.pale);
        }
    }
}
