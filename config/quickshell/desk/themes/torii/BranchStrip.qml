import QtQuick
import "Torii.js" as Torii

// The bare branch in blossom that runs along the bar at the height `level`, drawn over each of
// the `spans` ([from, to] abscissas) left visible between the panes.
Canvas {
    id: root

    property var spans: []
    property real level: height / 2

    onSpansChanged: requestPaint()
    onLevelChanged: requestPaint()

    Connections {
        target: Theme
        function onPaletteChanged() {
            root.requestPaint();
        }
    }

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        for (const [from, to] of spans) {
            if (to - from < 40)
                continue;
            Torii.branch(ctx, from, to, level, {
                amplitude: 4,
                gap: 68,
                bark: Theme.bark,
                shade: Theme.barkShade,
                snow: Theme.snow,
                tones: Theme.blossom
            });
        }
    }
}
