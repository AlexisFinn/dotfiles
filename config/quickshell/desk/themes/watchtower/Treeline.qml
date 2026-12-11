import QtQuick
import "Watch.js" as Watch

// A strip of country to lay along the bottom of a board: two ranges, the far one in violet and
// the nearer one in magenta, behind the dark pines of the foreground. `seed` shapes them.
Canvas {
    id: root

    property real seed: 1

    onWidthChanged: requestPaint()

    Connections {
        target: Theme
        function onPaletteChanged() {
            root.requestPaint();
        }
    }

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        const far = x => height * (0.62 - 0.5 * Watch.crest(x, seed, 90));
        const mid = x => height * (0.8 - 0.3 * Watch.crest(x, seed + 3, 60));
        const ground = x => height * (0.97 - 0.12 * Watch.crest(x, seed + 6, 120));
        Watch.ridge(ctx, 0, width, height, far, Theme.rangeViolet);
        Watch.ridge(ctx, 0, width, height, mid, Theme.rangeMagenta);
        Watch.ridge(ctx, 0, width, height, ground, Theme.night);
        Watch.treeline(ctx, 2, width - 2, ground, seed, height * 0.5, height * 0.42, height * 0.86, Theme.night);
    }
}
