import QtQuick
import "Jelly.js" as Jelly

// A small jellyfish, drawn in `tones` from its crown down. `stage` says how much of it shows:
// 0 a mere point, 1 the outline of its bell, 2 its bell filled, 3 its bell and its tentacles.
Canvas {
    id: medusa

    property int stage: 3
    property var tones: Theme.spectrum

    width: 20
    height: 24

    onStageChanged: requestPaint()
    onTonesChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        const cx = width / 2;
        const paint = Jelly.fade(ctx, 0, 2, 0, height - 1, tones);
        ctx.fillStyle = paint;
        ctx.strokeStyle = paint;
        ctx.lineJoin = "round";
        ctx.lineCap = "round";
        if (stage === 0) {
            ctx.beginPath();
            ctx.arc(cx, height * 0.4, 1.6, 0, 2 * Math.PI);
            ctx.fill();
            return;
        }
        const span = width - 4;
        const rise = height * 0.38;
        Jelly.bell(ctx, cx, 2.5, span, rise, 3, 0.9);
        if (stage >= 2)
            ctx.fill();
        ctx.lineWidth = 1.4;
        ctx.stroke();
        if (stage < 3)
            return;
        ctx.beginPath();
        const hang = height - rise - 5;
        const wave = hang * 0.9;
        Jelly.strand(ctx, cx - span / 3, 3 + rise, hang - 2, 1.7, wave, 0);
        Jelly.strand(ctx, cx, 3 + rise, hang, 1.7, wave, Math.PI);
        Jelly.strand(ctx, cx + span / 3, 3 + rise, hang - 2, 1.7, wave, Math.PI);
        ctx.lineWidth = 1.3;
        ctx.stroke();
    }
}
