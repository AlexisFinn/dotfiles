import QtQuick
import "Neon.js" as Neon

// What runs across the bar above the signs: the taut cable they hang from, at `Theme.cableLevel`,
// and two slack wires slung from tie to tie under it.
Canvas {
    id: strip

    onWidthChanged: requestPaint()

    Connections {
        target: Theme
        function onPaletteChanged() {
            strip.requestPaint();
        }
    }

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        const level = Theme.cableLevel;
        Neon.slack(ctx, -40, width + 40, level, 230, 7, Theme.faded(Theme.cable, 0.75));
        Neon.slack(ctx, -150, width + 40, level, 340, 11, Theme.faded(Theme.cable, 0.55));
        ctx.fillStyle = Theme.cable;
        ctx.fillRect(0, level - 1, width, 2);
        ctx.fillStyle = Theme.faded(Theme.metalLight, 0.7);
        ctx.fillRect(0, level - 1, width, 0.6);
    }
}
