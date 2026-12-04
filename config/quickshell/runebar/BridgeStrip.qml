import QtQuick
import "Rune.js" as Rune

// The arched footbridge that runs along the bar, its ends standing on `foot`, drawn over each
// of the `spans` ([from, to] abscissas) left visible between the panes, with fireflies adrift
// above its rails.
Canvas {
    id: root

    property var spans: []
    property real foot: height - 7

    onSpansChanged: requestPaint()
    onFootChanged: requestPaint()

    Connections {
        target: Theme
        function onPaletteChanged() {
            root.requestPaint();
        }
    }

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        spans.forEach(([from, to], span) => {
            if (to - from < 50)
                return;
            Rune.bridge(ctx, from, to, foot, {
                rise: 16,
                arch: 10,
                gap: 50,
                water: Theme.rune,
                wood: Theme.wood,
                light: Theme.woodLight,
                deep: Theme.woodDeep
            });
            const count = Math.floor((to - from) / 52);
            for (let index = 0; index < count; index++) {
                const key = span * 17 + index * 3.7;
                const x = from + 14 + (to - from - 28) * (index + 0.2 + 0.6 * Rune.noise(key)) / count;
                Rune.firefly(ctx, x, 4 + 8 * Rune.noise(key + 1), 1.5 + 1.3 * Rune.noise(key + 2), Theme.runeTones);
            }
        });
    }
}
