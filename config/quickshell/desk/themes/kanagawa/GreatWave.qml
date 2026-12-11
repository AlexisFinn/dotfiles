import QtQuick
import "Wave.js" as Wave

// The great wave, drawn once: it stands on its lower left corner and its crest hangs over its
// right half. `crestY` is how far down its box the tip of the crest hangs.
Canvas {
    id: root

    readonly property real crestY: height * 0.29
    // Where the hollow of the wave begins, from the left of its box.
    readonly property real hollowX: width * 0.5

    Connections {
        target: Theme
        function onPaletteChanged() {
            root.requestPaint();
        }
    }

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        Wave.greatWave(ctx, width, height, {
            ink: Theme.ink,
            indigo: Theme.indigo,
            blue: Theme.blue,
            pale: Theme.pale,
            foam: Theme.foam
        });
    }
}
