import QtQuick
import "Sky.js" as Sky

// The graduated ring of the planisphere, `radius` out from its middle. It is painted once and
// turned as a whole.
Canvas {
    id: root

    property real radius: 440

    width: 2 * Math.ceil(radius) + 4
    height: width

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        Sky.dial(ctx, width / 2, height / 2, radius, Theme.gold, "11px " + Theme.font);
    }
}
