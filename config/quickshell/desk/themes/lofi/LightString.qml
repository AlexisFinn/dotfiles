import QtQuick
import "Lofi.js" as Lofi

// The string of lights lying along the bar, drawn over each of the `spans` ([from, to]
// abscissas) left visible between the panes.
Canvas {
    id: root

    property var spans: []

    onSpansChanged: requestPaint()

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
            if (to - from < 30)
                continue;
            Lofi.string(ctx, from, to, height / 2, {
                amplitude: 6,
                gap: 74,
                radius: 4.2,
                wire: Theme.wire,
                color: Theme.glow,
                deep: Theme.glowDeep
            });
        }
    }
}
