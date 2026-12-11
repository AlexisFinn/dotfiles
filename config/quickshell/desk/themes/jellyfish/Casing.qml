import QtQuick
import "Jelly.js" as Jelly

// A housing of the suit, of whatever size it is given: flat slate inside a fine cream outline,
// its top left and bottom right corners cut off, with a few strokes of shade in the latter.
Canvas {
    id: casing

    property int cut: 7
    property int hatches: 3
    property int gap: 4
    property color tone: Theme.suit
    property color rim: Theme.faded(Theme.cream, 0.75)

    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    onToneChanged: requestPaint()
    onRimChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        Jelly.housing(ctx, 0.5, 0.5, width - 1, height - 1, cut);
        ctx.fillStyle = tone;
        ctx.fill();
        Jelly.hatch(ctx, 0.5, 0.5, width - 1, height - 1, cut, hatches, gap, Theme.suitShade);
        Jelly.housing(ctx, 0.5, 0.5, width - 1, height - 1, cut);
        ctx.strokeStyle = rim;
        ctx.lineWidth = 1;
        ctx.stroke();
    }
}
