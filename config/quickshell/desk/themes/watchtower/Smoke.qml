import QtQuick

// A wisp of smoke that curls up from the bottom of the item, wider as it rises.
Canvas {
    id: root

    property color tone: Theme.textDim

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        // The wisp sways about the middle of the item, further as it rises, and thins out to
        // a point at both ends.
        const sway = t => width * (0.5 + 0.3 * Math.sin(t * 2 * Math.PI * 1.1) * t);
        const girth = t => width * (0.04 + 0.16 * Math.sin(Math.PI * Math.min(1, t * 1.15)));
        ctx.beginPath();
        ctx.moveTo(sway(0), height);
        for (let step = 1; step <= 24; step++)
            ctx.lineTo(sway(step / 24) + girth(step / 24), height * (1 - step / 24));
        for (let step = 24; step >= 0; step--)
            ctx.lineTo(sway(step / 24) - girth(step / 24), height * (1 - step / 24));
        ctx.closePath();
        ctx.fillStyle = tone;
        ctx.fill();
    }
}
