.pragma library

// The low-poly drawings: flat facets, bands of them, plates with cut corners, teeth, the skull
// and the tongue. Every drawing depends only on its arguments, random parts included.

// A source of numbers from 0 to 1 that gives the same series for the same seed.
function dice(seed) {
    let state = (Math.imul(seed + 1, 2654435761) >>> 0) || 1;
    return function () {
        state ^= state << 13;
        state >>>= 0;
        state ^= state >>> 17;
        state ^= state << 5;
        state >>>= 0;
        return state / 4294967296;
    };
}

// One flat facet through `points` (x, y, x, y…). The stroke in `joint` leaves a thin dark line
// between two neighbours.
function facet(ctx, points, color, joint) {
    ctx.beginPath();
    ctx.moveTo(points[0], points[1]);
    for (let i = 2; i < points.length; i += 2)
        ctx.lineTo(points[i], points[i + 1]);
    ctx.closePath();
    ctx.fillStyle = color;
    ctx.fill();
    if (joint) {
        ctx.strokeStyle = joint;
        ctx.lineWidth = 1;
        ctx.stroke();
    }
}

// A tone of `tones` drawn at random, or `spark` once in a while.
function pick(roll, tones, spark, chance) {
    const tone = tones[Math.floor(roll() * tones.length)];
    return spark && roll() < chance ? spark : tone;
}

// A band of triangles `length` long and `depth` deep from (x, y), along the x axis or down the
// y axis when `upright`: a zigzag between its two edges, each triangle about `step` wide.
// `mirrored` draws the second half as the reflection of the first.
function band(ctx, x, y, length, depth, step, upright, mirrored, roll, tones, spark, chance, joint) {
    const span = mirrored ? length / 2 : length;
    const count = Math.max(1, Math.round(span / step));
    const pitch = span / count;
    const near = [], far = [];
    for (let i = 0; i <= count; i++) {
        const loose = i > 0 && i < count ? (roll() - 0.5) * 0.4 * pitch : 0;
        near.push(i * pitch + loose);
        far.push(Math.min(span, (i + 0.5) * pitch + (roll() - 0.5) * 0.4 * pitch));
    }
    far[count] = span;
    const put = (a, b) => upright ? [x + b, y + a] : [x + a, y + b];
    const draw = (a1, b1, a2, b2, a3, b3, tone) => {
        facet(ctx, [...put(a1, b1), ...put(a2, b2), ...put(a3, b3)], tone, joint);
        if (mirrored)
            facet(ctx, [...put(length - a1, b1), ...put(length - a2, b2), ...put(length - a3, b3)], tone, joint);
    };
    for (let i = 0; i < count; i++) {
        draw(near[i], 0, near[i + 1], 0, far[i], depth, pick(roll, tones, spark, chance));
        draw(far[i], depth, far[i + 1], depth, near[i + 1], 0, pick(roll, tones, spark, chance));
    }
    draw(0, 0, far[0], depth, 0, depth, pick(roll, tones, spark, chance));
}

// The outline of a plate `width` by `height` whose corners are cut by `cuts` (top left, top
// right, bottom right, bottom left).
function platePath(ctx, width, height, cuts) {
    const inset = 0.5;
    ctx.beginPath();
    ctx.moveTo(cuts[0], inset);
    ctx.lineTo(width - cuts[1], inset);
    ctx.lineTo(width - inset, cuts[1]);
    ctx.lineTo(width - inset, height - cuts[2]);
    ctx.lineTo(width - cuts[2], height - inset);
    ctx.lineTo(cuts[3], height - inset);
    ctx.lineTo(inset, height - cuts[3]);
    ctx.lineTo(inset, cuts[0]);
    ctx.closePath();
}

// The three facets that fill a cut corner. (cx, cy) is the corner of the uncut plate and
// (sx, sy) point from it into the plate. `tones` go from the lightest to the darkest.
function corner(ctx, cx, cy, sx, sy, cut, roll, tones, joint) {
    const at = (u, v) => [cx + sx * u, cy + sy * v];
    const heart = at(cut * (0.85 + 0.3 * roll()), cut * (0.85 + 0.3 * roll()));
    const a = at(cut, 0.5), b = at(0.5, cut);
    const along = at(cut * (2.1 + 0.9 * roll()), 0.5);
    const down = at(0.5, cut * (1.8 + 0.8 * roll()));
    const first = Math.floor(roll() * 2);
    facet(ctx, [...a, ...b, ...heart], tones[first], joint);
    facet(ctx, [...a, ...along, ...heart], tones[2 + Math.floor(roll() * 2)], joint);
    facet(ctx, [...b, ...down, ...heart], tones[3 - first], joint);
}

// A plate: black inside a fine edge, with facets in each cut corner. `sparks` is the family
// of one corner in four (`lit`), the others take `tones`.
function plate(ctx, width, height, cuts, seed, fill, edge, tones, sparks, lit, joint) {
    const roll = dice(seed);
    platePath(ctx, width, height, cuts);
    ctx.fillStyle = fill;
    ctx.fill();
    ctx.save();
    ctx.clip();
    const corners = [[0, 0, 1, 1], [width, 0, -1, 1], [width, height, -1, -1], [0, height, 1, -1]];
    for (let i = 0; i < 4; i++) {
        if (cuts[i] < 3)
            continue;
        const c = corners[i];
        corner(ctx, c[0], c[1], c[2], c[3], cuts[i], roll, i === lit ? sparks : tones, joint);
    }
    ctx.restore();
    platePath(ctx, width, height, cuts);
    ctx.strokeStyle = edge;
    ctx.lineWidth = 1;
    ctx.stroke();
}

// A tooth as a shard of two facets: its base on the line y = `root`, `girth` wide about x, its
// tip `reach` away (downwards when positive) and `lean` aside.
function tooth(ctx, x, root, girth, reach, lean, split, light, shade, joint) {
    const tipX = x + lean, tipY = root + reach;
    const cut = x - girth / 2 + girth * split;
    facet(ctx, [x - girth / 2, root, cut, root, tipX, tipY], light, null);
    facet(ctx, [cut, root, x + girth / 2, root, tipX, tipY], shade, null);
    if (joint) {
        ctx.beginPath();
        ctx.moveTo(x - girth / 2, root);
        ctx.lineTo(x + girth / 2, root);
        ctx.lineTo(tipX, tipY);
        ctx.closePath();
        ctx.strokeStyle = joint;
        ctx.lineWidth = 1;
        ctx.stroke();
    }
}

// A row of `count` teeth `pitch` apart about the middle of `width`, the same on both halves:
// their bases on y = `root`, their tips up to `reach` away.
function teeth(ctx, width, root, count, pitch, reach, seed, light, shade, joint) {
    const roll = dice(seed);
    const half = Math.ceil(count / 2);
    for (let i = 0; i < half; i++) {
        const twin = count - 1 - i;
        const offset = (i - (count - 1) / 2) * pitch;
        const size = (i % 2 ? 0.62 : 0.85) + 0.15 * roll();
        const lean = i === twin ? 0 : (roll() - 0.5) * 0.6 * pitch;
        const split = 0.3 + 0.25 * roll();
        const girth = pitch * (0.72 + 0.2 * roll());
        tooth(ctx, width / 2 + offset, root, girth, reach * size, lean, split, light, shade, joint);
        if (twin !== i)
            tooth(ctx, width / 2 - offset, root, girth, reach * size, -lean, 1 - split, shade, light, joint);
    }
}

// The top of the skull seen from the front, `width` by `height`, the same on both halves: two
// rows of facets under a low dome.
function skull(ctx, width, height, seed, tones, spark, joint) {
    const roll = dice(seed);
    const half = width / 2;
    const xs = [0, 0.14, 0.42, 0.74, 1];
    const crown = [0.7, 0.36, 0.08, 0, 0.02];
    const top = [], mid = [], foot = [];
    for (let i = 0; i < xs.length; i++) {
        const inner = i > 0 && i < xs.length - 1;
        top.push([xs[i] * half, crown[i] * height]);
        mid.push([(xs[i] + (inner ? (roll() - 0.5) * 0.1 : 0)) * half, (crown[i] + (1 - crown[i]) * (0.4 + 0.25 * roll())) * height]);
        foot.push([(xs[i] + (inner ? (roll() - 0.5) * 0.12 : 0)) * half, height]);
    }
    const draw = (a, b, c) => {
        const tone = pick(roll, tones, spark, 0.1);
        facet(ctx, [a[0], a[1], b[0], b[1], c[0], c[1]], tone, joint);
        facet(ctx, [width - a[0], a[1], width - b[0], b[1], width - c[0], c[1]], tone, joint);
    };
    const quad = (a, b, c, d) => {
        if (roll() < 0.5) {
            draw(a, b, c);
            draw(a, c, d);
        } else {
            draw(a, b, d);
            draw(b, c, d);
        }
    };
    for (let i = 0; i < xs.length - 1; i++) {
        quad(top[i], top[i + 1], mid[i + 1], mid[i]);
        quad(mid[i], mid[i + 1], foot[i + 1], foot[i]);
    }
}

// An eye of the skull in a box `width` by `height`: a slanted shard, high at its outer end and
// low at its inner one, in four facets with a glint. `flipped` draws the eye of the other side.
function eye(ctx, width, height, flipped, tones, glint, joint) {
    const at = (u, v) => [(flipped ? 1 - u : u) * width, v * height];
    const outer = at(0, 0.12), brow = at(0.5, 0), inner = at(1, 0.84);
    const under = at(0.55, 1), cheek = at(0.14, 0.7), heart = at(0.5, 0.48);
    facet(ctx, [...outer, ...brow, ...heart], tones[1], joint);
    facet(ctx, [...brow, ...inner, ...heart], tones[0], joint);
    facet(ctx, [...inner, ...under, ...heart], tones[1], joint);
    facet(ctx, [...under, ...cheek, ...heart], tones[2], joint);
    facet(ctx, [...cheek, ...outer, ...heart], tones[0], joint);
    facet(ctx, [...at(0.3, 0.3), ...at(0.4, 0.34), ...at(0.33, 0.48)], glint, null);
}

// The spine of the tongue about its root: x, y and half its width at each joint. It comes
// thin out of the dark of the throat, leaves the mouth sideways, sags, and curls up to its tip.
const tongueSpine = [[-34, -9, 8], [0, 0, 26], [40, 6, 31], [84, 30, 29], [120, 66, 25], [160, 92, 21],
    [202, 96, 16], [234, 78, 11], [248, 48, 7], [244, 22, 3.5], [232, 6, 0]];

// How far the tongue reaches right of its root and under it, and how far its edge goes above
// and left of the root.
const tongueReach = { right: 262, below: 122, above: 34, left: 44 };

// The tongue, its root at (x, y): two facets per length of its spine, the lit ones on its
// upper side. The first lengths, still in the throat, take the `dark` tones.
function tongue(ctx, x, y, seed, lights, shades, dark, joint) {
    const roll = dice(seed);
    const left = [], right = [];
    for (let i = 0; i < tongueSpine.length; i++) {
        const here = tongueSpine[i];
        const before = tongueSpine[Math.max(0, i - 1)], after = tongueSpine[Math.min(tongueSpine.length - 1, i + 1)];
        const dx = after[0] - before[0], dy = after[1] - before[1];
        const norm = Math.hypot(dx, dy) || 1;
        left.push([x + here[0] + dy / norm * here[2], y + here[1] - dx / norm * here[2]]);
        right.push([x + here[0] - dy / norm * here[2], y + here[1] + dx / norm * here[2]]);
    }
    for (let i = 0; i < tongueSpine.length - 1; i++) {
        const light = i < 2 ? dark[i] : lights[Math.floor(roll() * lights.length)];
        const shade = i < 2 ? dark[0] : shades[Math.floor(roll() * shades.length)];
        if (roll() < 0.5) {
            facet(ctx, [...left[i], ...left[i + 1], ...right[i]], light, joint);
            facet(ctx, [...right[i], ...left[i + 1], ...right[i + 1]], shade, joint);
        } else {
            facet(ctx, [...left[i], ...left[i + 1], ...right[i + 1]], light, joint);
            facet(ctx, [...left[i], ...right[i + 1], ...right[i]], shade, joint);
        }
    }
}

// A small cut stone that fills `width` by `height`, in four facets from the tones of a family.
function gem(ctx, width, height, tones, joint) {
    const head = [width * 0.45, 0], side = [width, height * 0.38];
    const foot = [width * 0.55, height], back = [0, height * 0.58];
    const heart = [width * 0.5, height * 0.46];
    facet(ctx, [...back, ...head, ...heart], tones[0], joint);
    facet(ctx, [...head, ...side, ...heart], tones[1], joint);
    facet(ctx, [...side, ...foot, ...heart], tones[2], joint);
    facet(ctx, [...foot, ...back, ...heart], tones[3], joint);
}

// A band of `count` triangles that point up and down in turn, each `size` wide and `height`
// tall; the first `load` take `lit` tones, the others `dead`.
function tally(ctx, count, size, height, load, lit, dead) {
    for (let i = 0; i < count; i++) {
        const x = i * (size / 2 + 1);
        const tones = i < load ? lit : dead;
        const points = i % 2 ? [x, 0, x + size, 0, x + size / 2, height] : [x, height, x + size, height, x + size / 2, 0];
        facet(ctx, points, tones[i % tones.length], null);
    }
}

// The blade that holds the chosen row, `width` by `height`: a long body in two facets with a
// point at each end, from `tones` lightest to darkest. The two facets of the body meet without
// a joint, which would strike through what is written on them.
function blade(ctx, width, height, tones, joint) {
    const nose = [3, height * 0.56], tail = [width - 3, height * 0.42];
    const a = [20, 3.5], b = [width - 24, 3.5], c = [width - 15, height - 3.5], d = [17, height - 3.5];
    facet(ctx, [...a, ...b, ...c, ...d], tones[2], joint);
    facet(ctx, [...a, ...b, ...d], tones[1], null);
    facet(ctx, [...nose, ...a, ...d], tones[0], joint);
    facet(ctx, [...b, ...tail, ...c], tones[3], joint);
}
