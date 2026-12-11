import QtQuick
import "Jelly.js" as Jelly

// A band of shade as the pen draws it: slanted strokes of uneven lengths that hang from the top
// edge of the box.
Canvas {
    id: shading

    property color tone: Theme.suitShade
    property int gap: 5

    onWidthChanged: requestPaint()
    onToneChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        Jelly.shade(ctx, 0, 0, width, height, gap, tone, 2);
    }
}
