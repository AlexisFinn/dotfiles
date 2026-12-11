.pragma library

// Drawing of the enchanted-glade motifs on a canvas context: rune swirls that glow, fireflies,
// worn stones lit by the moon, moss, grass and flowers, an arched footbridge and a cottage whose
// eaves sweep up into scrolls. Shapes are flat dabs of paint, with no outline.

function faded(color, alpha) {
    return Qt.rgba(color.r, color.g, color.b, alpha);
}

// A repeatable number between 0 and 1 for each `seed`.
function noise(seed) {
    const value = Math.sin(seed * 127.1 + 11.7) * 43758.5453;
    return value - Math.floor(value);
}

// One touch of the brush: an ellipse `length` by `width` about (x, y), turned by `angle`.
function dab(ctx, x, y, length, width, angle, color) {
    ctx.save();
    ctx.translate(x, y);
    ctx.rotate(angle);
    ctx.beginPath();
    ctx.ellipse(-length / 2, -width / 2, length, width);
    ctx.fillStyle = color;
    ctx.fill();
    ctx.restore();
}

// A soft light about (x, y) that dies out at `radius`.
function glow(ctx, x, y, radius, color, strength) {
    const light = ctx.createRadialGradient(x, y, 0, x, y, radius);
    light.addColorStop(0, faded(color, strength));
    light.addColorStop(0.45, faded(color, strength * 0.35));
    light.addColorStop(1, faded(color, 0));
    ctx.beginPath();
    ctx.arc(x, y, radius, 0, 2 * Math.PI);
    ctx.fillStyle = light;
    ctx.fill();
}

// A firefly at (x, y): a bright speck `size` across in its own halo. `tones`: { mid, core }.
function firefly(ctx, x, y, size, tones) {
    glow(ctx, x, y, size * 3.6, tones.mid, 0.55);
    dab(ctx, x, y, size, size, 0, tones.core);
}

// Traces the rune swirl about (cx, cy): a spiral that winds `turns` times from the centre out
// to `radius`, leaving towards the angle `start`, followed as far as `upTo` (0 to 1) of its
// way.
function swirl(ctx, cx, cy, radius, turns, start, upTo) {
    const steps = Math.ceil(turns * 30);
    const last = Math.round(steps * Math.min(Math.max(upTo, 0), 1));
    ctx.beginPath();
    for (let step = 0; step <= last; step++) {
        const way = step / steps;
        const reach = radius * (0.1 + 0.9 * Math.pow(way, 1.15));
        const angle = start + turns * 2 * Math.PI * way;
        const x = cx + Math.cos(angle) * reach;
        const y = cy + Math.sin(angle) * reach;
        if (step === 0)
            ctx.moveTo(x, y);
        else
            ctx.lineTo(x, y);
    }
}

// Where the swirl of the same arguments ends.
function swirlEnd(cx, cy, radius, turns, start, upTo) {
    const way = Math.min(Math.max(upTo, 0), 1);
    const reach = radius * (0.1 + 0.9 * Math.pow(way, 1.15));
    const angle = start + turns * 2 * Math.PI * way;
    return [cx + Math.cos(angle) * reach, cy + Math.sin(angle) * reach];
}

// A rune carved about (cx, cy): the whole swirl as a groove, and its first `lit` (0 to 1) of
// the way aglow.
// `o`: { turns, start, width, groove, edge, tones, halo }: the groove is `width` wide, in the
// `groove` colour with the `edge` colour catching the light below it; the lit part is painted
// in `tones` ({ deep, mid, core }), under a halo `halo` wide.
function rune(ctx, cx, cy, radius, lit, o) {
    ctx.lineCap = "round";
    ctx.lineJoin = "round";
    if (o.groove) {
        swirl(ctx, cx + 0.6, cy + 0.8, radius, o.turns, o.start, 1);
        ctx.lineWidth = o.width;
        ctx.strokeStyle = o.edge;
        ctx.stroke();
        swirl(ctx, cx, cy, radius, o.turns, o.start, 1);
        ctx.lineWidth = o.width;
        ctx.strokeStyle = o.groove;
        ctx.stroke();
    }
    if (lit <= 0)
        return;
    if (o.halo > 0)
        glow(ctx, cx, cy, radius + o.halo, o.tones.mid, 0.34);
    swirl(ctx, cx, cy, radius, o.turns, o.start, lit);
    ctx.lineWidth = o.width + 3;
    ctx.strokeStyle = faded(o.tones.mid, 0.28);
    ctx.stroke();
    swirl(ctx, cx, cy, radius, o.turns, o.start, lit);
    ctx.lineWidth = o.width;
    ctx.strokeStyle = o.tones.mid;
    ctx.stroke();
    swirl(ctx, cx, cy, radius, o.turns, o.start, lit);
    ctx.lineWidth = Math.max(0.8, o.width * 0.4);
    ctx.strokeStyle = o.tones.core;
    ctx.stroke();
}

// Traces the closed shape through `points`, each corner rounded by its own radius.
function rounded(ctx, points, radii) {
    const count = points.length;
    ctx.beginPath();
    for (let index = 0; index < count; index++) {
        const corner = points[index];
        const before = points[(index + count - 1) % count];
        const after = points[(index + 1) % count];
        const toBefore = Math.hypot(before[0] - corner[0], before[1] - corner[1]);
        const toAfter = Math.hypot(after[0] - corner[0], after[1] - corner[1]);
        const radius = Math.min(radii[index], toBefore / 2, toAfter / 2);
        const fromX = corner[0] + (before[0] - corner[0]) * radius / toBefore;
        const fromY = corner[1] + (before[1] - corner[1]) * radius / toBefore;
        if (index === 0)
            ctx.moveTo(fromX, fromY);
        else
            ctx.lineTo(fromX, fromY);
        ctx.quadraticCurveTo(corner[0], corner[1], corner[0] + (after[0] - corner[0]) * radius / toAfter, corner[1] + (after[1] - corner[1]) * radius / toAfter);
    }
    ctx.closePath();
}

// Traces a worn stone that fills the box (x, y, width, height) or so: no two seeds give the
// same corners.
function stone(ctx, x, y, width, height, seed) {
    const shift = (key, reach) => (noise(seed * 1.3 + key) - 0.5) * reach;
    const corners = [[x + shift(1, 3), y + shift(2, 3.4)], [x + width + shift(3, 3), y + shift(4, 3.4)], [x + width + shift(5, 3), y + height + shift(6, 2.4)], [x + shift(7, 3), y + height + shift(8, 2.4)]];
    rounded(ctx, corners, [0, 1, 2, 3].map(key => 5.5 + 6.5 * noise(seed + key * 2.9)));
}

// Fills the shape that `trace` draws as a stone under the moon, which stands at the top left:
// a pale rim `rim` wide on that side, a dark one on the other. `tones`: { base, light, deep }.
function hewn(ctx, trace, tones, rim) {
    trace();
    ctx.fillStyle = tones.base;
    ctx.fill();
    ctx.save();
    trace();
    ctx.clip();
    ctx.save();
    ctx.translate(-rim, -rim);
    trace();
    ctx.lineWidth = rim * 2;
    ctx.strokeStyle = faded(tones.deep, 0.85);
    ctx.stroke();
    ctx.restore();
    ctx.translate(rim * 0.6, rim * 0.6);
    trace();
    ctx.lineWidth = rim * 1.2;
    ctx.strokeStyle = faded(tones.light, 0.7);
    ctx.stroke();
    ctx.restore();
}

// A crack through `points`: a dark hairline with the light caught on its lower lip.
function crack(ctx, points, tones) {
    const trace = (dx, dy) => {
        ctx.beginPath();
        ctx.moveTo(points[0][0] + dx, points[0][1] + dy);
        for (const point of points.slice(1))
            ctx.lineTo(point[0] + dx, point[1] + dy);
    };
    ctx.lineCap = "round";
    ctx.lineJoin = "round";
    trace(0.8, 0.9);
    ctx.lineWidth = 1;
    ctx.strokeStyle = faded(tones.light, 0.32);
    ctx.stroke();
    trace(0, 0);
    ctx.lineWidth = 1.2;
    ctx.strokeStyle = faded(tones.deep, 0.9);
    ctx.stroke();
}

// The point at `t` (0 to 1) of the cubic curve through the four control points.
function cubic(p0, p1, p2, p3, t) {
    const u = 1 - t;
    const mix = axis => u * u * u * p0[axis] + 3 * u * u * t * p1[axis] + 3 * u * t * t * p2[axis] + t * t * t * p3[axis];
    return [mix(0), mix(1)];
}

// The points of the level line from x0 to x1 at the height `edge(x)` gives.
function along(x0, x1, edge) {
    const points = [];
    for (let x = x0; x < x1; x += 3)
        points.push([x, edge(x)]);
    points.push([x1, edge(x1)]);
    return points;
}

// Moss lying on the line through `points`, up to `depth` thick and thinning out at both ends:
// dark cushions, paler ones over them towards the light and a few bright specks. Now and then
// a strand hangs up to `hang` below the line. `tones`: { deep, mid, light }.
function moss(ctx, points, depth, seed, tones, hang) {
    const lengths = [0];
    for (let index = 1; index < points.length; index++)
        lengths.push(lengths[index - 1] + Math.hypot(points[index][0] - points[index - 1][0], points[index][1] - points[index - 1][1]));
    const total = lengths[lengths.length - 1];
    const at = distance => {
        let index = 1;
        while (index < points.length - 1 && lengths[index] < distance)
            index++;
        const part = (distance - lengths[index - 1]) / Math.max(lengths[index] - lengths[index - 1], 0.001);
        return [points[index - 1][0] + (points[index][0] - points[index - 1][0]) * part, points[index - 1][1] + (points[index][1] - points[index - 1][1]) * part];
    };
    const layers = [[tones.deep, 1, 0, 0.42], [tones.mid, 0.6, 0.3, 0.8], [tones.light, 0.17, 0.6, 1.1]];
    layers.forEach(([color, grow, lift, pace], layer) => {
        let index = 0;
        for (let distance = depth * 0.3; distance < total - depth * 0.2; index++) {
            const key = seed + index * 1.7 + layer * 31;
            const ends = Math.sqrt(Math.max(0, Math.min(1, distance / (depth * 1.4), (total - distance) / (depth * 1.4))));
            const thick = depth * ends * (0.4 + 0.75 * noise(key));
            const [x, y] = at(distance);
            if (layer === 0 && hang > 0 && noise(key + 3) > 0.6) {
                ctx.beginPath();
                ctx.moveTo(x, y);
                ctx.lineTo(x + 1.5 * (noise(key + 4) - 0.5), y + hang * ends * (0.3 + 0.7 * noise(key + 5)));
                ctx.lineCap = "round";
                ctx.lineWidth = Math.max(1.2, depth * 0.2);
                ctx.strokeStyle = noise(key + 6) > 0.5 ? tones.deep : tones.mid;
                ctx.stroke();
            }
            // The cushions lie flat and run into each other; the specks of light are few.
            const shown = layer < 2 ? thick * grow > 0.5 : noise(key + 8) > 0.45;
            if (shown) {
                const size = thick * grow;
                const flat = layer === 0 ? 1.45 : 1.7;
                dab(ctx, x - lift * thick * 0.5 + (layer ? depth * 0.5 * (noise(key + 9) - 0.5) : 0), y - thick * 0.18 - lift * thick * (0.3 + 0.5 * noise(key + 2)), size * (layer === 0 ? 3 : 2.4), size * flat, 0, color);
            }
            distance += depth * pace * (0.6 + 0.8 * noise(key + 1));
        }
    });
}

// Grass from x0 to x1, rooted at the height `ground(x)` gives: blades up to `height` tall that
// lean one way or the other, `pitch` apart or so. `tones`: { deep, mid, light }.
function grass(ctx, x0, x1, ground, height, pitch, seed, tones) {
    ctx.lineCap = "round";
    let index = 0;
    for (let x = x0; x < x1; index++) {
        const key = seed + index * 2.1;
        const tall = height * (0.35 + 0.65 * noise(key));
        const lean = (noise(key + 1) - 0.5) * tall * 0.9;
        const foot = ground(x);
        ctx.beginPath();
        ctx.moveTo(x, foot);
        ctx.quadraticCurveTo(x + lean * 0.1, foot - tall * 0.65, x + lean, foot - tall);
        ctx.lineWidth = 1 + 0.9 * noise(key + 2);
        const pick = noise(key + 3);
        ctx.strokeStyle = pick < 0.45 ? tones.deep : pick < 0.85 ? tones.mid : tones.light;
        ctx.stroke();
        x += pitch * (0.5 + noise(key + 4));
    }
}

// A flower on a stalk rooted at (x, ground): `height` tall, its head `size` across leaning
// `lean` sideways.
function flower(ctx, x, ground, height, lean, size, stalk, petal, heart) {
    ctx.beginPath();
    ctx.moveTo(x, ground);
    ctx.quadraticCurveTo(x, ground - height * 0.6, x + lean, ground - height);
    ctx.lineCap = "round";
    ctx.lineWidth = 1.1;
    ctx.strokeStyle = stalk;
    ctx.stroke();
    for (let turn = 0; turn < 5; turn++) {
        const angle = turn * 2 * Math.PI / 5 + lean;
        dab(ctx, x + lean + Math.cos(angle) * size * 0.3, ground - height + Math.sin(angle) * size * 0.3, size * 0.62, size * 0.44, angle, petal);
    }
    dab(ctx, x + lean, ground - height, size * 0.32, size * 0.32, 0, heart);
}

// An arched footbridge from x0 to x1, its ends standing on `foot`: a deck, two rails and posts
// with pointed heads, lit from the top left.
// `o`: { rise, arch, gap, wood, light, deep }: the posts are `rise` tall and `gap` apart or so;
// the middle of the bridge is `arch` higher than its ends.
function bridge(ctx, x0, x1, foot, o) {
    const span = x1 - x0;
    const lift = x => o.arch * Math.sin(Math.PI * (x - x0) / span);
    const line = (height, width, color) => {
        ctx.beginPath();
        ctx.moveTo(x0, foot - height);
        for (let x = x0 + 4; x < x1; x += 4)
            ctx.lineTo(x, foot - height - lift(x));
        ctx.lineTo(x1, foot - height);
        ctx.lineWidth = width;
        ctx.strokeStyle = color;
        ctx.stroke();
    };
    ctx.lineCap = "butt";
    ctx.lineJoin = "round";
    // The stream under the bridge: a few ripples that catch the light.
    if (o.water) {
        for (let index = 0; index < span / 26; index++) {
            const from = x0 + 12 + (span - 50) * noise(index * 2.9 + span);
            const level = foot + 1.5 + 3 * noise(index * 1.3 + 4);
            ctx.beginPath();
            ctx.moveTo(from, level);
            ctx.lineTo(from + 9 + 17 * noise(index + 2), level);
            ctx.lineWidth = 1;
            ctx.strokeStyle = faded(o.water, 0.25 + 0.45 * noise(index + 7));
            ctx.stroke();
        }
    }
    // The deck: a thick plank that carries the arch, in shade underneath.
    line(-2.2, 2, faded(o.deep, 0.85));
    line(0, 3.4, o.wood);
    line(1.5, 0.9, faded(o.light, 0.6));
    for (const height of [o.rise * 0.45, o.rise * 0.82]) {
        line(height - 1.3, 1.4, faded(o.deep, 0.75));
        line(height, 2.4, o.wood);
        line(height + 1, 0.8, faded(o.light, 0.7));
    }

    const count = Math.max(2, Math.round(span / o.gap));
    for (let index = 0; index < count; index++) {
        const x = Math.round(x0 + span * (index + 0.5) / count);
        const base = foot - lift(x) + 2;
        const head = base - o.rise - 2;
        ctx.fillStyle = o.wood;
        ctx.fillRect(x - 2.5, head, 5, base - head);
        ctx.fillStyle = o.deep;
        ctx.fillRect(x + 0.6, head, 1.9, base - head);
        ctx.fillStyle = faded(o.light, 0.8);
        ctx.fillRect(x - 2.5, head, 1, base - head);
        // The head: a cap wider than the post, cut to a point.
        ctx.beginPath();
        ctx.moveTo(x - 3.8, head + 0.5);
        ctx.lineTo(x, head - 5);
        ctx.lineTo(x + 3.8, head + 0.5);
        ctx.closePath();
        ctx.fillStyle = o.wood;
        ctx.fill();
        ctx.beginPath();
        ctx.moveTo(x, head - 5);
        ctx.lineTo(x + 3.8, head + 0.5);
        ctx.lineTo(x + 0.6, head + 0.5);
        ctx.closePath();
        ctx.fillStyle = o.deep;
        ctx.fill();
        ctx.beginPath();
        ctx.moveTo(x - 3.6, head + 0.3);
        ctx.lineTo(x, head - 4.8);
        ctx.lineWidth = 1;
        ctx.strokeStyle = faded(o.light, 0.85);
        ctx.stroke();
    }
}

// The roof of the cottage, from x to x + width with its eaves at the height `eave`: two hollow
// slopes of slate that sweep up past the walls, edged with a pale board over a line of gold and
// curled into a scroll at each end.
// `o`: { rise, overhang, lift, depth, board, curl, rows, tile, tileDeep, edge, gold }: the
// ridge is `rise` above the eaves; each slope runs `overhang` past its lowest point and ends
// `lift` higher; the roof is `depth` thick at the eaves; the board is `board` wide and the
// scrolls `curl` in radius; the slates lie in rows `rows` tall. `reach` and `belly` (0 to 1,
// optional) say how far from the ridge and how high the slopes stay hollow.
function roof(ctx, x, eave, width, o) {
    const half = width / 2;
    const cx = x + half;
    const hookX = o.overhang * 0.45;
    const hookY = eave + o.lift * 0.6;
    const reach = o.reach ?? 0.3;
    const belly = o.belly ?? 0.12;
    const slopes = () => {
        ctx.moveTo(x, eave - o.lift);
        ctx.bezierCurveTo(x + hookX, hookY, cx - half * reach, eave - o.rise * belly, cx, eave - o.rise);
        ctx.bezierCurveTo(cx + half * reach, eave - o.rise * belly, x + width - hookX, hookY, x + width, eave - o.lift);
    };
    const shape = () => {
        ctx.beginPath();
        slopes();
        ctx.quadraticCurveTo(x + width - o.overhang * 0.5, eave + o.depth * 0.8, x + width - o.overhang, eave + o.depth);
        ctx.lineTo(x + o.overhang, eave + o.depth);
        ctx.quadraticCurveTo(x + o.overhang * 0.5, eave + o.depth * 0.8, x, eave - o.lift);
        ctx.closePath();
    };

    ctx.save();
    shape();
    const shade = ctx.createLinearGradient(0, eave - o.rise, 0, eave + o.depth);
    shade.addColorStop(0, o.tile);
    shade.addColorStop(1, o.tileDeep);
    ctx.fillStyle = shade;
    ctx.fill();
    shape();
    ctx.clip();
    ctx.lineWidth = 1;
    ctx.strokeStyle = faded(o.tileDeep, 0.75);
    let row = 0;
    for (let y = eave - o.rise + o.rows * 0.4; y < eave + o.depth + o.rows; y += o.rows, row++) {
        for (let sx = x + (row % 2) * o.rows * 0.9; sx < x + width + o.rows; sx += o.rows * 1.8) {
            ctx.beginPath();
            ctx.arc(sx, y - o.rows * 0.5, o.rows * 0.95, 0.12 * Math.PI, 0.88 * Math.PI);
            ctx.stroke();
        }
    }
    ctx.restore();

    ctx.lineCap = "round";
    ctx.lineJoin = "round";
    ctx.beginPath();
    ctx.moveTo(x + o.overhang, eave + o.depth);
    ctx.lineTo(x + width - o.overhang, eave + o.depth);
    ctx.lineWidth = 1;
    ctx.strokeStyle = faded(o.gold, 0.7);
    ctx.stroke();

    ctx.save();
    ctx.translate(0, o.board * 0.62);
    ctx.beginPath();
    slopes();
    ctx.lineWidth = o.board;
    ctx.strokeStyle = o.gold;
    ctx.stroke();
    ctx.restore();
    ctx.beginPath();
    slopes();
    ctx.lineWidth = o.board;
    ctx.strokeStyle = o.edge;
    ctx.stroke();

    // Each scroll carries on from the end of its slope and winds in over the roof.
    const run = Math.hypot(hookX, hookY - eave + o.lift);
    const outward = hookX / run;
    const upward = (hookY - eave + o.lift) / run;
    for (const way of [1, -1]) {
        const tipX = way === 1 ? x : x + width;
        const centreX = tipX + way * upward * o.curl;
        const centreY = eave - o.lift - outward * o.curl;
        const from = Math.atan2(outward, -way * upward);
        ctx.beginPath();
        for (let step = 0; step <= 30; step++) {
            const part = step / 30;
            const angle = from + way * part * 2.5 * Math.PI;
            const reach = o.curl * (1 - 0.78 * part);
            ctx.lineTo(centreX + Math.cos(angle) * reach, centreY + Math.sin(angle) * reach);
        }
        ctx.lineWidth = o.board * 0.85;
        ctx.strokeStyle = o.edge;
        ctx.stroke();
    }
}

// Points along the top of the roof of the same arguments, from `from` to `to`: 0 is the left
// eave, 1 the ridge and 2 the right eave.
function roofTop(x, eave, width, o, from, to) {
    const half = width / 2;
    const cx = x + half;
    const hookX = o.overhang * 0.45;
    const hookY = eave + o.lift * 0.6;
    const reach = o.reach ?? 0.3;
    const belly = o.belly ?? 0.12;
    const left = [[x, eave - o.lift], [x + hookX, hookY], [cx - half * reach, eave - o.rise * belly], [cx, eave - o.rise]];
    const right = [[cx, eave - o.rise], [cx + half * reach, eave - o.rise * belly], [x + width - hookX, hookY], [x + width, eave - o.lift]];
    const points = [];
    for (let at = from; at <= to + 0.001; at += 0.02) {
        const curve = at < 1 ? left : right;
        points.push(cubic(curve[0], curve[1], curve[2], curve[3], at < 1 ? at : at - 1));
    }
    return points;
}

// Traces a standing stone in the box (x, y, width, height): a leaning monolith whose shoulders
// round off, over the topmost `dome` of its height, into an uneven crown.
function menhir(ctx, x, y, width, height, dome) {
    const curves = menhirCurves(x, y, width, height, dome);
    ctx.beginPath();
    ctx.moveTo(curves[0][0][0], curves[0][0][1]);
    for (const curve of curves)
        ctx.bezierCurveTo(curve[1][0], curve[1][1], curve[2][0], curve[2][1], curve[3][0], curve[3][1]);
    ctx.closePath();
}

// The five curves of that outline: up the left side, over the left shoulder to the crown, along
// the crown to a chipped corner, down the right shoulder, and down the right side.
function menhirCurves(x, y, width, height, dome) {
    const foot = y + height;
    const side = Math.min(height, dome + (height - dome) * 0.5);
    const at = (across, down) => [x + width * across, y + dome * down];
    return [[[x + width * 0.03, foot], [x - width * 0.014, foot - (height - dome) * 0.5], at(-0.006, 1.05), at(0.04, 0.62)], [at(0.04, 0.62), at(0.085, 0.2), at(0.2, -0.02), at(0.43, 0.02)], [at(0.43, 0.02), at(0.56, 0.035), at(0.68, 0.06), at(0.775, 0.17)], [at(0.775, 0.17), at(0.8, 0.3), at(0.935, 0.34), at(0.965, 0.8)], [at(0.965, 0.8), at(1.0, 1.1), [x + width * 1.012, y + side], [x + width * 0.98, foot]]];
}

// Points along the crown of that outline, from `from` to `to`: 0 is the foot of the left
// shoulder, 1 the top of the crown, 2 its chipped corner and 3 the foot of the right shoulder.
function menhirCrown(x, y, width, height, dome, from, to) {
    const curves = menhirCurves(x, y, width, height, dome);
    const points = [];
    for (let at = from; at <= to + 0.001; at += 0.04) {
        const part = Math.min(Math.floor(at), 2);
        const curve = curves[part + 1];
        points.push(cubic(curve[0], curve[1], curve[2], curve[3], at - part));
    }
    return points;
}

// A lesser standing stone in the box (x, y, width, height), with moss on its crown and its rune
// awake. `seed` sets its moss apart. `o`: { stone, moss, rune }: the tones of each.
function waystone(ctx, x, y, width, height, seed, o) {
    const dome = height * 0.35;
    hewn(ctx, () => menhir(ctx, x, y, width, height, dome), o.stone, 2);
    moss(ctx, menhirCrown(x, y, width, height, dome, 0.25, 2.3), width * 0.082, seed, o.moss, width * 0.125);
    rune(ctx, x + width * 0.52, y + height * 0.42, width * 0.2, 1, {
        turns: 1.7,
        start: 2.3,
        width: Math.max(1.4, width * 0.036),
        groove: null,
        tones: o.rune,
        halo: width * 0.27
    });
}

// The points of the quadratic curve from `a` through the control `c` to `b`, `count` steps apart.
function arc(a, c, b, count) {
    const points = [];
    for (let step = 0; step <= count; step++) {
        const t = step / count;
        const u = 1 - t;
        points.push([u * u * a[0] + 2 * u * t * c[0] + t * t * b[0], u * u * a[1] + 2 * u * t * c[1] + t * t * b[1]]);
    }
    return points;
}

// A limb along the quadratic curve from `a` through the control `c` to `b`: `from` wide at `a`,
// it thins to `to` at `b`. `color` must be opaque.
function taper(ctx, a, c, b, from, to, color) {
    const points = arc(a, c, b, 16);
    ctx.lineCap = "round";
    ctx.strokeStyle = color;
    for (let step = 0; step < 16; step++) {
        ctx.beginPath();
        ctx.moveTo(points[step][0], points[step][1]);
        ctx.lineTo(points[step + 1][0], points[step + 1][1]);
        ctx.lineWidth = from + (to - from) * (step + 0.5) / 16;
        ctx.stroke();
    }
}

// A cottage `width` wide standing on `ground` from `x`: plank walls, a doorway full of
// lamplight, and a tall roof with a round lit window in its gable.
// `o`: { wall, wallDeep, post, lamp, lampCore, roof }: `roof` holds the colours of `roof()`.
function cottage(ctx, x, ground, width, o) {
    const wallWidth = width * 0.6;
    const wallX = x + (width - wallWidth) / 2;
    const wallHeight = width * 0.36;
    const cx = x + width / 2;
    const eave = ground - wallHeight;

    glow(ctx, cx, ground - wallHeight * 0.3, width * 0.62, o.lamp, 0.4);
    ctx.fillStyle = o.wallDeep;
    ctx.fillRect(wallX, eave - 2, wallWidth, wallHeight + 2);
    ctx.fillStyle = faded(o.wall, 0.8);
    for (let plank = wallX + 3; plank < wallX + wallWidth - 2; plank += 5)
        ctx.fillRect(plank, eave, 1, wallHeight);

    // The doorway: a round-headed opening between two stone posts.
    const doorWidth = wallWidth * 0.36;
    const doorHeight = wallHeight * 0.82;
    const light = ctx.createLinearGradient(0, ground - doorHeight, 0, ground);
    light.addColorStop(0, o.lamp);
    light.addColorStop(1, o.lampCore);
    ctx.beginPath();
    ctx.moveTo(cx - doorWidth / 2, ground);
    ctx.lineTo(cx - doorWidth / 2, ground - doorHeight + doorWidth / 2);
    ctx.arc(cx, ground - doorHeight + doorWidth / 2, doorWidth / 2, Math.PI, 0);
    ctx.lineTo(cx + doorWidth / 2, ground);
    ctx.closePath();
    ctx.fillStyle = light;
    ctx.fill();
    ctx.fillStyle = o.post;
    ctx.fillRect(cx - doorWidth / 2 - 4, eave, 4, wallHeight);
    ctx.fillRect(cx + doorWidth / 2, eave, 4, wallHeight);
    ctx.fillRect(wallX - 1, eave, 3.4, wallHeight);
    ctx.fillRect(wallX + wallWidth - 2.4, eave, 3.4, wallHeight);
    // A small lit window on each side of the door.
    const pane = wallWidth * 0.1;
    for (const windowX of [wallX + wallWidth * 0.11, wallX + wallWidth * 0.79]) {
        ctx.fillStyle = o.lampCore;
        ctx.fillRect(windowX, ground - wallHeight * 0.62, pane, pane * 1.25);
        ctx.fillStyle = o.wallDeep;
        ctx.fillRect(windowX + pane / 2 - 0.5, ground - wallHeight * 0.62, 1, pane * 1.25);
    }

    const rise = width * 0.42;
    roof(ctx, x, eave, width, Object.assign({
        rise,
        overhang: width * 0.2,
        lift: width * 0.1,
        depth: 3,
        board: Math.max(2.2, width * 0.028),
        curl: width * 0.05,
        rows: 5,
        reach: 0.42,
        belly: 0.4
    }, o.roof));

    // The round window in the gable, with its cross of glazing bars.
    const windowY = eave - rise * 0.4;
    const windowRadius = width * 0.072;
    glow(ctx, cx, windowY, windowRadius * 3.4, o.lamp, 0.5);
    dab(ctx, cx, windowY, windowRadius * 2 + 2.4, windowRadius * 2 + 2.4, 0, o.roof.edge);
    dab(ctx, cx, windowY, windowRadius * 2, windowRadius * 2, 0, o.lampCore);
    ctx.fillStyle = o.wallDeep;
    ctx.fillRect(cx - 0.6, windowY - windowRadius, 1.2, windowRadius * 2);
    ctx.fillRect(cx - windowRadius, windowY - 0.6, windowRadius * 2, 1.2);
}
