.pragma library

// The drawings of the jellyfish theme: the housings of the suit and the jellyfish itself.

// A number from 0 to 1 that depends only on `seed`.
function noise(seed) {
    const value = Math.sin(seed * 127.1 + 311.7) * 43758.5453;
    return value - Math.floor(value);
}

// A gradient through `tones`, evenly spread from (x0, y0) to (x1, y1).
function fade(ctx, x0, y0, x1, y1, tones) {
    const gradient = ctx.createLinearGradient(x0, y0, x1, y1);
    for (let index = 0; index < tones.length; index++)
        gradient.addColorStop(index / (tones.length - 1), tones[index]);
    return gradient;
}

// Traces a housing of the suit: a box whose top left and bottom right corners are cut off.
function housing(ctx, x, y, w, h, cut) {
    ctx.beginPath();
    ctx.moveTo(x + cut, y);
    ctx.lineTo(x + w, y);
    ctx.lineTo(x + w, y + h - cut);
    ctx.lineTo(x + w - cut, y + h);
    ctx.lineTo(x, y + h);
    ctx.lineTo(x, y + cut);
    ctx.closePath();
}

// Shades the cut bottom right corner of a housing with `count` strokes parallel to the cut,
// `gap` apart, each one shorter than the one before as they climb away from the corner.
function hatch(ctx, x, y, w, h, cut, count, gap, tone) {
    ctx.strokeStyle = tone;
    ctx.lineWidth = 1;
    ctx.beginPath();
    for (let index = 1; index <= count; index++) {
        const reach = cut + index * gap;
        const kept = 1 - 0.75 * index / (count + 1);
        ctx.moveTo(x + w - 2, y + h - reach + 2);
        ctx.lineTo(x + w - 2 - (reach - 4) * kept, y + h - reach + 2 + (reach - 4) * kept);
    }
    ctx.stroke();
}

// Traces a dome `w` wide and `h` high, its crown at (cx, top). `spread` narrows it about its
// axis, from 1 for the whole width down to 0 for the axis itself.
function dome(ctx, cx, top, w, h, spread) {
    const half = spread * w / 2;
    const base = top + h;
    ctx.moveTo(cx - half, base);
    ctx.bezierCurveTo(cx - half * 1.1, base - h * 0.92, cx - half * 0.5, top, cx, top);
    ctx.bezierCurveTo(cx + half * 0.5, top, cx + half * 1.1, base - h * 0.92, cx + half, base);
}

// Traces the bell of a jellyfish: that dome over a rim of `lobes` scallops, which hang `dip`
// below it.
function bell(ctx, cx, top, w, h, lobes, dip) {
    ctx.beginPath();
    dome(ctx, cx, top, w, h, 1);
    const step = w / lobes;
    const right = cx + w / 2;
    for (let index = 0; index < lobes; index++)
        ctx.quadraticCurveTo(right - (index + 0.5) * step, top + h + 2 * dip, right - (index + 1) * step, top + h);
    ctx.closePath();
}

// Traces the ribs of that bell: a line from the crown down to each joint between two scallops.
function ribs(ctx, cx, top, w, h, lobes) {
    ctx.beginPath();
    for (let index = Math.ceil(lobes / 2); index < lobes; index++)
        dome(ctx, cx, top, w, h, 2 * index / lobes - 1);
}

// Traces a tentacle that hangs `length` down from (x, y): a line that sways `sway` to each side,
// more and more towards its tip, one wave every `wave`.
function strand(ctx, x, y, length, sway, wave, phase) {
    const step = Math.max(1, Math.min(3, length / 12));
    const calm = Math.min(18, length * 0.3);
    ctx.moveTo(x, y);
    for (let down = step; down <= length; down += step) {
        const swing = sway * (0.3 + 0.7 * down / length) * Math.min(1, down / calm);
        ctx.lineTo(x + swing * Math.sin(2 * Math.PI * down / wave + phase), y + down);
    }
}

// Fills `count` motes of light scattered in the box (x, y, w, h), up to `size` across.
function motes(ctx, x, y, w, h, count, size, seed) {
    for (let index = 0; index < count; index++) {
        const radius = size * (0.35 + 0.65 * noise(seed + index * 3.1)) / 2;
        ctx.beginPath();
        ctx.arc(x + w * noise(seed + index * 1.7 + 5), y + h * noise(seed + index * 2.3 + 9), radius, 0, 2 * Math.PI);
        ctx.fill();
    }
}

// Shades the box (x, y, w, h) with slanted strokes `gap` apart that hang from its top edge, of
// uneven lengths up to `h`.
function shade(ctx, x, y, w, h, gap, tone, seed) {
    ctx.strokeStyle = tone;
    ctx.lineWidth = 1;
    ctx.beginPath();
    for (let at = 0; at + h * 0.5 <= w; at += gap) {
        const drop = h * (0.45 + 0.55 * noise(seed + at));
        ctx.moveTo(x + at + drop * 0.5, y);
        ctx.lineTo(x + at, y + drop);
    }
    ctx.stroke();
}

// Traces a box with rounded corners.
function pill(ctx, x, y, w, h, radius) {
    ctx.beginPath();
    ctx.moveTo(x + radius, y);
    ctx.arcTo(x + w, y, x + w, y + h, radius);
    ctx.arcTo(x + w, y + h, x, y + h, radius);
    ctx.arcTo(x, y + h, x, y, radius);
    ctx.arcTo(x, y, x + w, y, radius);
    ctx.closePath();
}

// Draws an astronaut seen from the front, 72 wide and 96 high before `scale`, the top of the
// helmet at (cx, top): flat shapes in `tones.suit` and `tones.shade` inside a line of
// `tones.line`, with a dark visor that catches two glints. Each limb is drawn on both sides of
// the axis.
function astronaut(ctx, cx, top, scale, tones) {
    ctx.save();
    ctx.translate(cx, top);
    ctx.scale(scale, scale);
    ctx.lineWidth = 1.4;
    ctx.lineJoin = "round";
    ctx.strokeStyle = tones.line;
    const part = (fill) => {
        ctx.fillStyle = fill;
        ctx.fill();
        ctx.stroke();
    };

    pill(ctx, -21, 32, 42, 30, 5);
    part(tones.shade);
    for (let side = -1; side <= 1; side += 2) {
        ctx.save();
        ctx.scale(side, 1);
        // The leg and its boot.
        pill(ctx, 2, 60, 12, 27, 4);
        part(tones.suit);
        pill(ctx, 1, 83, 15, 9, 4);
        part(tones.shade);
        // The arm, held a little away from the body, and its glove.
        ctx.save();
        ctx.translate(15, 39);
        ctx.rotate(-0.5);
        pill(ctx, -5, 0, 11, 25, 5);
        part(tones.suit);
        pill(ctx, -5.5, 21, 12, 10, 5);
        part(tones.shade);
        ctx.restore();
        ctx.restore();
    }
    pill(ctx, -15, 33, 30, 32, 6);
    part(tones.suit);
    pill(ctx, -7, 45, 14, 10, 2);
    part(tones.dark);

    ctx.beginPath();
    ctx.arc(0, 18, 17, 0, 2 * Math.PI);
    part(tones.suit);
    pill(ctx, -11.5, 9.5, 23, 18, 8.5);
    part(tones.dark);
    ctx.lineWidth = 1.6;
    ctx.lineCap = "round";
    ctx.strokeStyle = tones.glints[0];
    ctx.beginPath();
    ctx.arc(0, 18.5, 6.5, Math.PI * 1.05, Math.PI * 1.45);
    ctx.stroke();
    ctx.strokeStyle = tones.glints[1];
    ctx.beginPath();
    ctx.arc(0, 18.5, 6.5, Math.PI * 0.05, Math.PI * 0.45);
    ctx.stroke();
    ctx.restore();
}
