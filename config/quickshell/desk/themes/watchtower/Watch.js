.pragma library

// A steady pseudo-random number in [0, 1) for `n`.
function noise(n) {
    const s = Math.sin(n * 127.1 + 311.7) * 43758.5453;
    return s - Math.floor(s);
}

// The outline of a range at `x`, from 0 to 1: summits `span` apart joined by straight slopes,
// notched by smaller ones.
function crest(x, seed, span) {
    const level = (at, shift) => {
        const cell = Math.floor(at);
        const t = at - cell;
        return noise(cell + shift) * (1 - t) + noise(cell + 1 + shift) * t;
    };
    return 0.72 * level(x / span, seed * 17.3) + 0.28 * level(x * 3.3 / span, seed * 29.1 + 7);
}

// Fills what lies under `lie(x)` from `x0` to `x1`, down to `floor`.
function ridge(ctx, x0, x1, floor, lie, color) {
    ctx.beginPath();
    ctx.moveTo(x0, floor);
    for (let x = x0; x < x1; x += 3)
        ctx.lineTo(x, lie(x));
    ctx.lineTo(x1, lie(x1));
    ctx.lineTo(x1, floor);
    ctx.closePath();
    ctx.fillStyle = color;
    ctx.fill();
}

// Adds a pine to the current path: a spire of drooping tiers, `spread` wide on each side at its
// skirt, on a short trunk that stands on `foot`.
function pinePath(ctx, x, foot, height, spread) {
    const tiers = Math.max(3, Math.round(height / 8));
    const tip = foot - height;
    const skirt = foot - height * 0.1;
    const trunk = Math.max(0.8, height * 0.03);
    const step = (skirt - tip) / tiers;
    const reach = index => spread * Math.pow(index / tiers, 0.8);

    ctx.moveTo(x, tip);
    for (let index = 1; index <= tiers; index++) {
        ctx.lineTo(x + reach(index), tip + index * step);
        if (index < tiers)
            ctx.lineTo(x + reach(index) * 0.45, tip + index * step - step * 0.18);
    }
    ctx.lineTo(x + trunk, skirt - step * 0.18);
    ctx.lineTo(x + trunk, foot);
    ctx.lineTo(x - trunk, foot);
    ctx.lineTo(x - trunk, skirt - step * 0.18);
    for (let index = tiers; index >= 1; index--) {
        if (index < tiers)
            ctx.lineTo(x - reach(index) * 0.45, tip + index * step - step * 0.18);
        ctx.lineTo(x - reach(index), tip + index * step);
    }
    ctx.closePath();
}

// Fills a row of pines that stand on `lie(x)` from `x0` to `x1`, about `gap` apart and from
// `low` to `high` tall, the tall ones rarer. `size(x)`, if given, scales the pines along the row.
function treeline(ctx, x0, x1, lie, seed, gap, low, high, color, size) {
    ctx.beginPath();
    let index = 0;
    for (let x = x0 + gap * noise(seed); x < x1; x += gap * (0.55 + 0.9 * noise(seed + index * 1.7))) {
        index++;
        const scale = size ? size(x) : 1;
        if (scale <= 0.05)
            continue;
        const height = scale * (low + (high - low) * Math.pow(noise(seed * 3.1 + index * 2.3), 1.6));
        pinePath(ctx, x, lie(x) + 2, height, height * (0.17 + 0.07 * noise(seed + index * 5.1)));
    }
    ctx.fillStyle = color;
    ctx.fill();
}

// A pagoda roof about `cx`: its two slopes sag from the ends of a ridge at `top`, `ridge` long
// on each side of the middle, down to eaves `half` out on each side, whose tips turn up `lift`
// above the lower edge, `drop` below the ridge. The roof is filled with `tone` under a finial
// `spire` tall, and the ridge and the slope on the side of the moon are edged with `light`.
function roof(ctx, cx, top, half, ridge, drop, lift, spire, tone, light) {
    const eave = top + drop;
    const run = half - ridge;
    const slope = (side, shift) => ctx.quadraticCurveTo(cx + side * (ridge + run * 0.5), top + drop * 0.74 + shift, cx + side * half, eave - lift + shift);
    ctx.beginPath();
    ctx.moveTo(cx - ridge, top);
    ctx.lineTo(cx + ridge, top);
    slope(1, 0);
    ctx.quadraticCurveTo(cx + half - run * 0.07, eave, cx + half - run * 0.2, eave);
    ctx.lineTo(cx - half + run * 0.2, eave);
    ctx.quadraticCurveTo(cx - half + run * 0.07, eave, cx - half, eave - lift);
    ctx.quadraticCurveTo(cx - ridge - run * 0.5, top + drop * 0.74, cx - ridge, top);
    ctx.closePath();
    ctx.fillStyle = tone;
    ctx.fill();

    const girth = Math.max(1, spire * 0.09);
    if (spire > 0) {
        ctx.fillRect(cx - girth, top - spire, 2 * girth, spire + 2);
        ctx.beginPath();
        ctx.arc(cx, top - spire * 0.45, girth * 2.1, 0, 2 * Math.PI);
        ctx.fill();
    }

    const line = Math.max(1, drop * 0.022);
    ctx.beginPath();
    ctx.moveTo(ridge > 0 ? cx - ridge : cx + girth, top + line / 2);
    ctx.lineTo(cx + ridge + (ridge > 0 ? 0 : girth), top + line / 2);
    slope(1, line / 2);
    ctx.lineWidth = line;
    ctx.strokeStyle = light;
    ctx.stroke();
}

// A trestle of timber from (x, y): `legs` posts that splay from `topWidth` to `bottomWidth` over
// `height`, tied by girts into `tiers` levels, each bay crossed by two braces.
function trestle(ctx, x, y, topWidth, bottomWidth, height, legs, tiers, post, color) {
    const centre = x + topWidth / 2;
    const at = (leg, level) => {
        const side = leg / (legs - 1) - 0.5;
        const span = topWidth + (bottomWidth - topWidth) * level;
        return [centre + side * span, y + height * level];
    };
    const line = (a, b, width) => {
        ctx.beginPath();
        ctx.moveTo(a[0], a[1]);
        ctx.lineTo(b[0], b[1]);
        ctx.lineWidth = width;
        ctx.stroke();
    };
    ctx.strokeStyle = color;
    ctx.lineCap = "butt";
    for (let tier = 0; tier < tiers; tier++) {
        const upper = tier / tiers;
        const lower = (tier + 1) / tiers;
        for (let leg = 0; leg < legs - 1; leg++) {
            line(at(leg, upper), at(leg + 1, lower), post * 0.42);
            line(at(leg + 1, upper), at(leg, lower), post * 0.42);
        }
        line(at(0, upper), at(legs - 1, upper), post * 0.7);
    }
    for (let leg = 0; leg < legs; leg++)
        line(at(leg, 0), at(leg, 1), post);
}

// The face of a fire danger dial: a half ring about (cx, cy), from `inner` to `outer`, cut into
// one sector for each of `tones`, low on the left.
function dialFace(ctx, cx, cy, inner, outer, tones, gap) {
    const count = tones.length;
    for (let index = 0; index < count; index++) {
        const from = Math.PI * (1 + index / count) + (index === 0 ? 0 : gap / 2);
        const to = Math.PI * (1 + (index + 1) / count) - (index === count - 1 ? 0 : gap / 2);
        ctx.beginPath();
        ctx.arc(cx, cy, outer, from, to, false);
        ctx.arc(cx, cy, inner, to, from, true);
        ctx.closePath();
        ctx.fillStyle = tones[index];
        ctx.fill();
    }
}
