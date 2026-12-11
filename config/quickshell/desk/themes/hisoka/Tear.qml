import QtQuick

// The tear painted under the magician's eye, drawn once.
Canvas {
    id: root

    property color tint: Theme.tear

    width: 10
    height: 15

    onTintChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        const r = width / 2 - 0.5;
        ctx.beginPath();
        ctx.moveTo(width / 2, 0.5);
        ctx.bezierCurveTo(width / 2 + r * 0.4, height * 0.35, width / 2 + r, height * 0.5, width / 2 + r, height - r - 0.5);
        ctx.arc(width / 2, height - r - 0.5, r, 0, Math.PI);
        ctx.bezierCurveTo(width / 2 - r, height * 0.5, width / 2 - r * 0.4, height * 0.35, width / 2, 0.5);
        ctx.closePath();
        ctx.fillStyle = tint;
        ctx.fill();
    }
}
