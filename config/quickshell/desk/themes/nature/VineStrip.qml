import QtQuick
import "Vine.js" as Vine

// The vine running along the bar, drawn over each of the `spans` ([from, to] abscissas) left
// visible between the panes. A blossom opens here and there, on a short stalk above the stems.
Canvas {
    id: root

    property var spans: []

    readonly property real wave: 44
    readonly property real amplitude: 3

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
        const y = height / 2;
        for (const [from, to] of spans) {
            if (to - from < 30)
                continue;
            const path = Vine.linePath(from, y, to, y);
            Vine.vine(ctx, path, {
                wave: wave,
                amplitude: amplitude,
                leafLength: 13,
                leafWidth: 2.2,
                weight: 1.15,
                pale: Theme.stem,
                mid: Theme.stemDeep,
                light: Theme.leaf,
                dark: Theme.leafDeep,
                deep: Theme.leafShade
            });

            // Flowers sit where the stems cross, clear of the leaves and of the panes.
            const crossings = Math.floor(path.length / (wave / 2));
            for (let index = 1; index < crossings; index++) {
                const s = index * wave / 2;
                if (s < 22 || s > path.length - 22)
                    continue;
                const above = index % 2 === 1;
                const side = above ? 1 : -1;
                if (index % 5 === 2) {
                    const p = Vine.offsetPoint(path, s, side * 7.5);
                    ctx.beginPath();
                    ctx.moveTo(p.x - 1.5, y);
                    ctx.quadraticCurveTo(p.x - 1.5, (y + p.y) / 2, p.x, p.y);
                    ctx.lineWidth = 0.9;
                    ctx.strokeStyle = Theme.stemDeep;
                    ctx.stroke();
                    Vine.blossom(ctx, p.x, p.y, 5.5, Theme.petal, Theme.petalDeep, Theme.heart, index * 0.7);
                } else if (index % 5 === 4) {
                    const p = Vine.offsetPoint(path, s, side * 5.5);
                    Vine.bud(ctx, p.x, p.y, 1.4, Theme.petalDeep);
                }
            }
        }
    }
}
