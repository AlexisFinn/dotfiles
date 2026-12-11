import QtQuick
import "Watch.js" as Watch

// The country that runs along the lower edge of the bar: a far range in violet, a nearer one in
// magenta, and the dark pines of the foreground. No pine stands within `clearings`, the spans
// [from, to] along the bar that something covers: only its foot would show.
Canvas {
    id: root

    property var clearings: []

    // Whether a pine may stand at `x`: 1 in the open, 0 in a clearing.
    function open(x) {
        for (let index = 0; index < clearings.length; index++) {
            if (x > clearings[index][0] - 5 && x < clearings[index][1] + 5)
                return 0;
        }
        return 1;
    }

    onWidthChanged: requestPaint()
    onClearingsChanged: requestPaint()

    Connections {
        target: Theme
        function onPaletteChanged() {
            root.requestPaint();
        }
    }

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        const far = x => height - 12 - 22 * Watch.crest(x, 2, 170);
        const mid = x => height - 7 - 13 * Watch.crest(x, 5, 110);
        const ground = x => height - 3 - 4 * Watch.crest(x, 8, 130);
        Watch.ridge(ctx, 0, width, height, far, Theme.rangeViolet);
        Watch.ridge(ctx, 0, width, height, mid, Theme.rangeMagenta);
        Watch.ridge(ctx, 0, width, height, ground, Theme.night);
        Watch.treeline(ctx, 0, width, ground, 9, 15, 13, 32, Theme.night, open);
    }
}
