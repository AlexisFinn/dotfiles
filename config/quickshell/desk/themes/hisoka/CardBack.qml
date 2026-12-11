import QtQuick

// The back of a playing card, drawn once: a lattice of diamonds inside a pale frame, with a
// star in a medallion at its middle.
Canvas {
    id: root

    property real radius: 14

    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    function rounded(ctx, x, y, w, h, r) {
        ctx.beginPath();
        ctx.moveTo(x + r, y);
        ctx.arcTo(x + w, y, x + w, y + h, r);
        ctx.arcTo(x + w, y + h, x, y + h, r);
        ctx.arcTo(x, y + h, x, y, r);
        ctx.arcTo(x, y, x + w, y, r);
        ctx.closePath();
    }

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        rounded(ctx, 0.75, 0.75, width - 1.5, height - 1.5, radius);
        ctx.fillStyle = Theme.card;
        ctx.fill();
        ctx.lineWidth = 1.5;
        ctx.strokeStyle = Theme.cardShade;
        ctx.stroke();

        const inset = Math.min(16, height * 0.08);
        rounded(ctx, inset, inset, width - 2 * inset, height - 2 * inset, radius * 0.5);
        ctx.fillStyle = Theme.back;
        ctx.fill();
        ctx.save();
        ctx.clip();
        ctx.lineWidth = 1.2;
        ctx.strokeStyle = Theme.backLight;
        const gap = 22;
        ctx.beginPath();
        for (let x = -height; x < width + height; x += gap) {
            ctx.moveTo(x, 0);
            ctx.lineTo(x + height * 0.7, height);
            ctx.moveTo(x, 0);
            ctx.lineTo(x - height * 0.7, height);
        }
        ctx.stroke();
        ctx.restore();

        const r = Math.min(width, height) * 0.17;
        ctx.beginPath();
        ctx.arc(width / 2, height / 2, r, 0, 2 * Math.PI);
        ctx.fillStyle = Theme.back;
        ctx.fill();
        ctx.lineWidth = 2;
        ctx.strokeStyle = Theme.gum;
        ctx.stroke();
        ctx.beginPath();
        for (let i = 0; i < 10; i++) {
            const reach = i % 2 === 0 ? r * 0.7 : r * 0.29;
            const angle = -Math.PI / 2 + (i * Math.PI) / 5;
            ctx.lineTo(width / 2 + reach * Math.cos(angle), height / 2 + reach * Math.sin(angle));
        }
        ctx.closePath();
        ctx.fillStyle = Theme.gum;
        ctx.fill();
    }
}
