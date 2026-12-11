.pragma library

// The cat of the alley, for the 2D context of a Canvas: a flat shape seen straight from behind,
// sitting upright with its feet about (x, y), 64 times `scale` high, its tail lying to the left.
// Colours are QML colours.

// Lays the outline of the cat without its tail, the same on both sides of its spine.
function trace(ctx, x, y, scale) {
    const p = (dx, dy) => [x + dx * scale, y + dy * scale];
    const side = way => {
        ctx.bezierCurveTo(...p(way * 14, -10), ...p(way * 12, -27), ...p(way * 6.4, -37.5));
        ctx.lineTo(...p(way * 5.6, -40));
        ctx.bezierCurveTo(...p(way * 9.6, -42.5), ...p(way * 10, -50), ...p(way * 7.6, -54.5));
        ctx.lineTo(...p(way * 8, -64));
        ctx.lineTo(...p(way * 2.6, -58.2));
    };
    // Down the left side: the same curves, walked from the ear to the foot.
    ctx.moveTo(...p(-2.6, -58.2));
    ctx.lineTo(...p(-8, -64));
    ctx.lineTo(...p(-7.6, -54.5));
    ctx.bezierCurveTo(...p(-10, -50), ...p(-9.6, -42.5), ...p(-5.6, -40));
    ctx.lineTo(...p(-6.4, -37.5));
    ctx.bezierCurveTo(...p(-12, -27), ...p(-14, -10), ...p(-11, 0));
    ctx.lineTo(...p(11, 0));
    side(1);
    ctx.bezierCurveTo(...p(1, -58.8), ...p(-1, -58.8), ...p(-2.6, -58.2));
    ctx.closePath();
}

function traceTail(ctx, x, y, scale) {
    ctx.moveTo(x - 8 * scale, y - 2.4 * scale);
    ctx.bezierCurveTo(x - 20 * scale, y + 1.5 * scale, x - 30 * scale, y - 1 * scale, x - 30 * scale, y - 12 * scale);
}

// The cat and its tail in one flat colour.
function cat(ctx, x, y, scale, body) {
    ctx.beginPath();
    trace(ctx, x, y, scale);
    ctx.fillStyle = body;
    ctx.fill();
    ctx.beginPath();
    traceTail(ctx, x, y, scale);
    ctx.lineCap = "round";
    ctx.lineWidth = 3.8 * scale;
    ctx.strokeStyle = body;
    ctx.stroke();
}

// The light of a sign on the right of the cat: a rim along its right side, its right ear and
// the top of its head.
function rim(ctx, x, y, scale, light) {
    ctx.save();
    ctx.beginPath();
    ctx.rect(x - 3 * scale, y - 70 * scale, 30 * scale, 68 * scale);
    ctx.clip();
    ctx.beginPath();
    trace(ctx, x, y, scale);
    ctx.clip();
    ctx.beginPath();
    trace(ctx, x, y, scale);
    ctx.lineWidth = 4.5 * scale;
    ctx.strokeStyle = light;
    ctx.stroke();
    ctx.restore();
}
