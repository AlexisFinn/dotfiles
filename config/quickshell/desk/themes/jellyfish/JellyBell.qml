import QtQuick
import "Jelly.js" as Jelly

// The bell of the great jellyfish: a dark dome ribbed and outlined in light, green at its crown
// and yellow then orange towards its scalloped rim, under a few motes of light. The dome stands
// `margin` in from the sides and the top of its box, and its rim hangs `dip` above the bottom.
Canvas {
    id: bell

    property int lobes: 10
    readonly property int margin: 16
    readonly property int dip: 5

    onWidthChanged: requestPaint()

    Connections {
        target: Theme
        function onPaletteChanged() {
            bell.requestPaint();
        }
    }

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        const cx = width / 2;
        const span = width - 2 * margin;
        const rise = height - margin - 2 * dip;
        const light = Jelly.fade(ctx, 0, margin, 0, height, [Theme.green, Theme.green, Theme.yellow, Theme.orange]);
        ctx.lineJoin = "round";

        Jelly.bell(ctx, cx, margin, span, rise, lobes, dip);
        ctx.fillStyle = Theme.hollow;
        ctx.fill();
        ctx.fillStyle = light;
        ctx.globalAlpha = 0.13;
        ctx.fill();

        ctx.strokeStyle = light;
        ctx.globalAlpha = 0.55;
        ctx.lineWidth = 1.2;
        Jelly.ribs(ctx, cx, margin, span, rise, lobes);
        ctx.stroke();

        ctx.globalAlpha = 1;
        ctx.lineWidth = 2.4;
        Jelly.bell(ctx, cx, margin, span, rise, lobes, dip);
        ctx.stroke();

        ctx.fillStyle = Theme.green;
        Jelly.motes(ctx, cx - span * 0.42, 0, span * 0.3, margin + rise * 0.3, 7, 4, 3);
        ctx.fillStyle = Theme.yellow;
        Jelly.motes(ctx, cx + span * 0.12, 0, span * 0.3, margin + rise * 0.3, 7, 4, 8);
    }
}
