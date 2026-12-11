.pragma library

// Drawing of the winter-shrine motifs on a canvas context: bare branches with clusters of
// blossom, drifting petals, snow lying on things, a gate, a snow-capped post, a bell and a
// wanderer.
// Shapes are flat dabs of paint, with no outline.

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

// A cluster of blossom about (x, y), a little over `radius` in reach: overlapping dabs, the
// deep ones first, the pale ones last and nearer the light, at the top left.
// `tones`: { deep, mid, pale }.
function cluster(ctx, x, y, radius, seed, tones) {
    const count = 6;
    for (let index = 0; index < count; index++) {
        const turn = noise(seed + index) * 2 * Math.PI;
        const reach = radius * 0.6 * noise(seed + index * 3.1 + 5);
        const size = radius * (1.25 - 0.13 * index);
        const lift = radius * 0.3 * index / (count - 1);
        const color = index < 2 ? tones.deep : index < 5 ? tones.mid : tones.pale;
        dab(ctx, x + Math.cos(turn) * reach - lift, y + Math.sin(turn) * reach - lift, size * 1.25, size, turn, color);
    }
}

// A closed bud at (x, y).
function bud(ctx, x, y, size, tones) {
    dab(ctx, x, y, size, size * 0.85, 0.5, tones.deep);
    dab(ctx, x - size * 0.14, y - size * 0.16, size * 0.5, size * 0.42, 0.5, tones.mid);
}

// The height of a branch at the abscissa `s` of a span of the given length: two slow waves,
// flattened towards both ends.
function meander(s, length, amplitude) {
    const ends = Math.min(1, s / 26, (length - s) / 26);
    const ease = ends * ends * (3 - 2 * ends);
    return ease * amplitude * (Math.sin(s / 37 + 0.6) * 0.65 + Math.sin(s / 15.5 + 2.1) * 0.35);
}

// A bough through `points`, tapering from `from` to `to` wide, over its own shade.
function bough(ctx, points, from, to, bark, shade) {
    ctx.lineCap = "round";
    ctx.lineJoin = "round";
    ctx.beginPath();
    ctx.moveTo(points[0][0] + 0.5, points[0][1] + 1.2);
    for (const point of points.slice(1))
        ctx.lineTo(point[0] + 0.5, point[1] + 1.2);
    ctx.lineWidth = (from + to) / 2;
    ctx.strokeStyle = shade;
    ctx.stroke();
    for (let index = 1; index < points.length; index++) {
        const along = (index - 1) / Math.max(points.length - 2, 1);
        ctx.beginPath();
        ctx.moveTo(points[index - 1][0], points[index - 1][1]);
        ctx.lineTo(points[index][0], points[index][1]);
        ctx.lineWidth = from + (to - from) * along;
        ctx.strokeStyle = bark;
        ctx.stroke();
    }
}

// A bare branch from (x0, y) to (x1, y): a pale line that wanders from knot to knot and forks
// every `gap` or so into a kinked twig with a spur, up and down in turn. Two twigs in three end
// in a cluster of blossom that sheds a petal or two downwind, the others in a bud; snow lies on
// the branch by some of the forks.
// `o`: { amplitude, gap, bark, shade, snow, tones }: `bark` is opaque.
function branch(ctx, x0, x1, y, o) {
    const length = x1 - x0;
    const knots = Math.max(2, Math.round(length / 17));
    const points = [[x0, y]];
    for (let knot = 1; knot < knots; knot++) {
        const s = (knot + 0.3 * (noise(knot + length) - 0.5)) * length / knots;
        points.push([x0 + s, y + meander(s, length, o.amplitude) + 1.6 * (noise(knot * 3.3 + length) - 0.5)]);
    }
    points.push([x1, y]);
    bough(ctx, points, 2.3, 1.8, o.bark, o.shade);

    const every = Math.max(2, Math.round(o.gap / 17));
    let index = 0;
    for (let knot = Math.ceil(every / 2); knot < knots - 1; knot += every, index++) {
        const base = points[knot];
        const way = index % 2 === 0 ? -1 : 1;
        const lean = 0.7 + 0.4 * noise(index + length);
        // There is less room under the branch than over it.
        const reach = (13 + 6 * noise(index * 1.7 + length)) * (way === 1 ? 0.7 : 1);
        const knee = [base[0] + Math.cos(lean) * reach * 0.5, base[1] + way * Math.sin(lean) * reach * 0.5];
        const tip = [knee[0] + Math.cos(lean * 0.45) * reach * 0.55, knee[1] + way * Math.sin(lean * 0.45) * reach * 0.55];
        const spur = [knee[0] + Math.cos(lean * 1.5) * reach * 0.36, knee[1] + way * Math.sin(lean * 1.5) * reach * 0.36];
        bough(ctx, [base, knee, tip], 1.5, 1, o.bark, o.shade);
        bough(ctx, [knee, spur], 1, 1, o.bark, o.shade);
        bud(ctx, spur[0], spur[1], 3.6, o.tones);

        if (index % 3 === 1) {
            bud(ctx, tip[0], tip[1], 4.6, o.tones);
        } else {
            cluster(ctx, tip[0], tip[1], (4.4 + 1.6 * noise(index * 5.3 + length)) * (way === 1 ? 0.85 : 1), index + length, o.tones);
            for (let shed = 0; shed < 2; shed++) {
                const seed = index * 7 + shed * 3 + length;
                const px = tip[0] + 11 + 14 * shed + 7 * noise(seed);
                const py = Math.min(Math.max(tip[1] + 4 + 9 * noise(seed + 1) * (shed + 1) * 0.7, y - 15), y + 15);
                if (px < x1 - 6)
                    dab(ctx, px, py, 4, 2.1, noise(seed + 2) * Math.PI, shed === 0 ? o.tones.mid : o.tones.pale);
            }
        }
        if (index % 2 === 0) {
            const before = points[knot - 1];
            dab(ctx, (before[0] + base[0]) / 2, (before[1] + base[1]) / 2 - 1.7, 11, 2.8, Math.atan2(base[1] - before[1], base[0] - before[0]), o.snow);
        }
    }
}

// How thick the snow lies at `x` on an edge that runs from x0 to x1: an uneven drift up to
// `depth` thick, thinning out at both ends.
function drift(x, x0, x1, depth, seed) {
    const ends = Math.max(0, Math.min(1, (x - x0) / 7, (x1 - x) / 7));
    return depth * Math.sqrt(ends) * (0.62 + 0.26 * Math.sin(x / 9.5 + seed) + 0.12 * Math.sin(x / 3.3 + seed * 2.3));
}

// Snow lying from x0 to x1 on the edge whose height `edge(x)` gives, shaded underneath.
function snowOn(ctx, x0, x1, edge, depth, seed, snow, shade) {
    ctx.beginPath();
    ctx.moveTo(x0, edge(x0) + 0.8);
    for (let x = x0; x < x1; x += 1.5)
        ctx.lineTo(x, edge(x) - drift(x, x0, x1, depth, seed));
    for (let x = x1; x > x0; x -= 3)
        ctx.lineTo(x, edge(x) + 0.8);
    ctx.closePath();
    ctx.fillStyle = snow;
    ctx.fill();

    ctx.beginPath();
    ctx.moveTo(x0 + 2, edge(x0 + 2) + 0.4);
    for (let x = x0 + 2; x < x1 - 2; x += 3)
        ctx.lineTo(x, edge(x) + 0.4);
    ctx.lineWidth = 1;
    ctx.strokeStyle = shade;
    ctx.stroke();
}

// Snow heaped on the level `ground` from x0 to x1, `depth(x)` deep, with its shade along the
// crest.
function bank(ctx, x0, x1, ground, depth, snow, shade) {
    ctx.beginPath();
    ctx.moveTo(x0, ground + 2);
    for (let x = x0; x <= x1; x += 2)
        ctx.lineTo(x, ground - depth(x));
    ctx.lineTo(x1, ground + 2);
    ctx.closePath();
    ctx.fillStyle = snow;
    ctx.fill();

    ctx.beginPath();
    ctx.moveTo(x0, ground - depth(x0) + 1.2);
    for (let x = x0; x <= x1; x += 3)
        ctx.lineTo(x, ground - depth(x) + 1.2);
    ctx.lineWidth = 1.2;
    ctx.strokeStyle = shade;
    ctx.stroke();
}

// The top edge of a gate lintel that spans `width` from `x`: level with `y` at both ends and
// `sag` lower in the middle, so that its ends sweep up.
function lintelEdge(x, width, y, sag) {
    return px => y + sag * (1 - Math.pow(Math.abs((px - x) / width * 2 - 1), 2.4));
}

// A shrine gate in the box (x, y, width, height), lit from the top left: two posts leaning in,
// a tie beam through them and a lintel with upswept ends lying across their heads.
// `o`: { sag, lintel, slant, inset, post, lean, tie, tieDepth, tieOut, timber, light, deep }:
// the lintel is `lintel` thick and its ends are cut `slant` back; the posts are `post` wide and
// stand `inset` in from the ends of the lintel, their heads `lean` further in; the tie beam is
// `tieDepth` thick, `tie` below `y`, and sticks `tieOut` out of the posts.
function gate(ctx, x, y, width, height, o) {
    gatePosts(ctx, x, y, width, height, o);
    gateLintel(ctx, x, y, width, o);
}

// The posts of that gate and the tie beam through them, without its lintel.
function gatePosts(ctx, x, y, width, height, o) {
    const top = lintelEdge(x, width, y, o.sag);
    const foot = y + height;

    for (const way of [1, -1]) {
        const outer = way === 1 ? x + o.inset : x + width - o.inset;
        const head = top(outer) + o.lintel - 1;
        const corners = [[outer, foot], [outer + way * o.lean, head], [outer + way * (o.lean + o.post * 0.88), head], [outer + way * o.post, foot]];
        const [left, right] = way === 1 ? [[corners[0], corners[1]], [corners[3], corners[2]]] : [[corners[3], corners[2]], [corners[0], corners[1]]];
        ctx.beginPath();
        ctx.moveTo(corners[0][0], corners[0][1]);
        for (const corner of corners.slice(1))
            ctx.lineTo(corner[0], corner[1]);
        ctx.closePath();
        ctx.fillStyle = o.timber;
        ctx.fill();
        // The side away from the light is in shade.
        ctx.beginPath();
        ctx.moveTo(right[0][0], right[0][1]);
        ctx.lineTo(right[1][0], right[1][1]);
        ctx.lineTo(right[1][0] - o.post * 0.32, right[1][1]);
        ctx.lineTo(right[0][0] - o.post * 0.36, right[0][1]);
        ctx.closePath();
        ctx.fillStyle = o.deep;
        ctx.fill();
        ctx.beginPath();
        ctx.moveTo(left[0][0] + 0.5, left[0][1]);
        ctx.lineTo(left[1][0] + 0.5, left[1][1]);
        ctx.lineWidth = 1;
        ctx.strokeStyle = o.light;
        ctx.stroke();
    }

    const tieTop = y + o.tie;
    const tieLeft = x + o.inset - o.tieOut;
    const tieWidth = width - 2 * (o.inset - o.tieOut);
    ctx.fillStyle = o.timber;
    ctx.fillRect(tieLeft, tieTop, tieWidth, o.tieDepth);
    ctx.fillStyle = o.deep;
    ctx.fillRect(tieLeft, tieTop + o.tieDepth * 0.66, tieWidth, o.tieDepth * 0.34);
    ctx.fillStyle = o.light;
    ctx.fillRect(tieLeft, tieTop, tieWidth, 1);
}

// The lintel of that gate alone.
function gateLintel(ctx, x, y, width, o) {
    const top = lintelEdge(x, width, y, o.sag);
    const under = px => top(px) + o.lintel;
    const trace = (edge, from, to) => {
        const step = from < to ? 3 : -3;
        for (let px = from; step > 0 ? px < to : px > to; px += step)
            ctx.lineTo(px, edge(px));
        ctx.lineTo(to, edge(to));
    };
    ctx.beginPath();
    ctx.moveTo(x, top(x));
    trace(top, x, x + width);
    trace(under, x + width - o.slant, x + o.slant);
    ctx.closePath();
    ctx.fillStyle = o.timber;
    ctx.fill();
    // The lower course of the lintel, set back in the shade of the upper one.
    ctx.beginPath();
    ctx.moveTo(x + o.slant * 0.6, top(x + o.slant * 0.6) + o.lintel * 0.6);
    trace(px => top(px) + o.lintel * 0.6, x + o.slant * 0.6, x + width - o.slant * 0.6);
    trace(under, x + width - o.slant, x + o.slant);
    ctx.closePath();
    ctx.fillStyle = o.deep;
    ctx.fill();
    ctx.beginPath();
    ctx.moveTo(x + o.slant, under(x + o.slant));
    trace(under, x + o.slant, x + width - o.slant);
    ctx.lineWidth = 1;
    ctx.strokeStyle = o.light;
    ctx.stroke();
}

// A snow stake, centred on `cx` with its foot at `bottom`: a notched post under a little roof,
// standing in front of the snow drifted about it, a dusting on the ground when `load` is 0 and
// up to the eaves when it is 1.
// `o`: { rise, span, timber, light, deep, cap, snow, shade }: the post is `rise` tall up to its
// eaves, the drift `span` wide; `cap` is the snow on the roof.
function stake(ctx, cx, bottom, load, o) {
    const eaves = bottom - o.rise;
    const peak = eaves - 5;
    const reach = 8;

    const height = 2.5 + (o.rise - 4.5) * Math.min(Math.max(load, 0), 1);
    const half = o.span / 2;
    const crest = bottom - height;
    const mound = () => {
        ctx.beginPath();
        ctx.moveTo(cx - half, bottom);
        ctx.bezierCurveTo(cx - half + 2, bottom - height * 1.08, cx - 6, crest, cx - 1, crest);
        ctx.bezierCurveTo(cx + 6, crest, cx + half - 2, bottom - height * 0.85, cx + half, bottom);
        ctx.closePath();
    };
    mound();
    ctx.fillStyle = o.snow;
    ctx.fill();
    // The side of the drift away from the light.
    ctx.save();
    mound();
    ctx.clip();
    ctx.beginPath();
    ctx.ellipse(cx + 3, crest + 1.5, half + 8, height + 12);
    ctx.fillStyle = o.shade;
    ctx.fill();
    ctx.restore();

    ctx.fillStyle = o.timber;
    ctx.fillRect(cx - 2.5, eaves, 5, o.rise);
    ctx.fillStyle = o.deep;
    ctx.fillRect(cx + 0.5, eaves, 2, o.rise);
    ctx.fillStyle = o.light;
    ctx.fillRect(cx - 2.5, eaves, 1, o.rise);
    for (let quarter = 1; quarter < 4; quarter++)
        ctx.fillRect(cx - 5.5, bottom - o.rise * quarter / 4 - 0.5, 3, 1);

    // The roof: two slopes sweeping up to the eaves, under a line of snow.
    ctx.beginPath();
    ctx.moveTo(cx - reach, eaves);
    ctx.quadraticCurveTo(cx - 3.5, eaves - 1.2, cx, peak);
    ctx.quadraticCurveTo(cx + 3.5, eaves - 1.2, cx + reach, eaves);
    ctx.lineTo(cx + reach - 2, eaves + 2.2);
    ctx.lineTo(cx - reach + 2, eaves + 2.2);
    ctx.closePath();
    ctx.fillStyle = o.timber;
    ctx.fill();
    ctx.fillStyle = o.light;
    ctx.fillRect(cx - reach + 2, eaves + 1.6, 2 * reach - 4, 0.8);
    ctx.beginPath();
    ctx.moveTo(cx - reach + 1.5, eaves - 1);
    ctx.quadraticCurveTo(cx - 3.5, eaves - 2.4, cx, peak - 0.8);
    ctx.quadraticCurveTo(cx + 3.5, eaves - 2.4, cx + reach - 1.5, eaves - 1);
    ctx.lineCap = "round";
    ctx.lineWidth = 2;
    ctx.strokeStyle = o.cap;
    ctx.stroke();
}

// A shrine bell hanging from its loop, lit from the top left, with snow on its crown: `cx` is
// its axis and `top` the top of a box 16 wide and 22 tall, both times `scale`.
// `tones`: { body, light, deep }.
function bell(ctx, cx, top, scale, tones, snow) {
    ctx.save();
    ctx.translate(cx, top);
    ctx.scale(scale, scale);
    ctx.lineCap = "round";

    ctx.beginPath();
    ctx.arc(0, 2.8, 1.9, 0, 2 * Math.PI);
    ctx.lineWidth = 1.3;
    ctx.strokeStyle = tones.body;
    ctx.stroke();

    const body = () => {
        ctx.beginPath();
        ctx.moveTo(-4.6, 9);
        ctx.bezierCurveTo(-4.6, 3.6, 4.6, 3.6, 4.6, 9);
        ctx.bezierCurveTo(4.8, 12.6, 5.4, 15.2, 7, 17.4);
        ctx.lineTo(-7, 17.4);
        ctx.bezierCurveTo(-5.4, 15.2, -4.8, 12.6, -4.6, 9);
        ctx.closePath();
    };
    body();
    ctx.fillStyle = tones.body;
    ctx.fill();
    // The side away from the light is in shade.
    ctx.save();
    body();
    ctx.clip();
    ctx.fillStyle = tones.deep;
    ctx.fillRect(1.8, 4, 6, 14);
    ctx.restore();

    // The lip, and the clapper that hangs below it.
    ctx.fillStyle = tones.light;
    ctx.fillRect(-7.6, 16.6, 15.2, 1.5);
    ctx.beginPath();
    ctx.arc(0, 20, 1.5, 0, 2 * Math.PI);
    ctx.fillStyle = tones.body;
    ctx.fill();

    ctx.beginPath();
    ctx.moveTo(-3.5, 6.4);
    ctx.quadraticCurveTo(0, 3.5, 3.5, 6.4);
    ctx.lineWidth = 1.8;
    ctx.strokeStyle = snow;
    ctx.stroke();
    ctx.restore();
}

// A wanderer in a straw hat and a cloak that the wind lifts behind, a sword at the hip, walking
// to the right with the feet on `ground`; `x` is the left of a box 20 wide and 25 tall, both
// times `scale`. Snow has settled on the hat.
function wanderer(ctx, x, ground, scale, color, snow) {
    ctx.save();
    ctx.translate(x + 20 * scale, ground - 25 * scale);
    ctx.scale(-scale, scale);
    ctx.fillStyle = color;
    ctx.strokeStyle = color;
    ctx.lineCap = "round";

    ctx.beginPath();
    ctx.moveTo(6.2, 6.5);
    ctx.lineTo(13.8, 6.5);
    ctx.bezierCurveTo(16.5, 10, 17.5, 15, 16.6, 19);
    ctx.lineTo(5.5, 19.2);
    ctx.lineTo(-0.5, 17);
    ctx.bezierCurveTo(3, 14.5, 4.8, 10, 6.2, 6.5);
    ctx.closePath();
    ctx.fill();

    const hat = () => {
        ctx.beginPath();
        ctx.moveTo(2.2, 6.4);
        ctx.lineTo(10, 1);
        ctx.lineTo(17.8, 6.4);
        ctx.quadraticCurveTo(10, 8, 2.2, 6.4);
        ctx.closePath();
    };
    hat();
    ctx.fill();
    ctx.save();
    hat();
    ctx.clip();
    ctx.beginPath();
    ctx.moveTo(4, 5.6);
    ctx.lineTo(10, 1.4);
    ctx.lineTo(16, 5.6);
    ctx.lineWidth = 1.5;
    ctx.strokeStyle = snow;
    ctx.stroke();
    ctx.restore();

    ctx.lineWidth = 1.9;
    ctx.beginPath();
    ctx.moveTo(8.2, 18);
    ctx.lineTo(6.6, 24.4);
    ctx.moveTo(11.8, 18);
    ctx.lineTo(13.6, 24.4);
    ctx.stroke();

    ctx.lineWidth = 0.9;
    ctx.beginPath();
    ctx.moveTo(14, 12);
    ctx.lineTo(21.5, 15.8);
    ctx.stroke();
    ctx.restore();
}

// A stroke of a loaded brush from (x, y), `width` long and `height` thick, in one flat tone:
// ragged where the brush lands, on the left, and trailing off in dry streaks on the right.
function brush(ctx, x, y, width, height, color, seed) {
    const streaks = Math.max(4, Math.round(height / 2));
    const pitch = height / streaks;
    ctx.lineCap = "round";
    ctx.strokeStyle = color;
    for (let index = 0; index < streaks; index++) {
        const level = y + (index + 0.5) * pitch;
        const rim = Math.abs((index + 0.5) / streaks - 0.5) * 2;
        const from = x + pitch + 3 + 7 * noise(seed + index) + 6 * rim * rim;
        const to = x + width - pitch - 3 - (0.06 + 0.2 * noise(seed + index * 2.7 + 1)) * width;
        ctx.beginPath();
        ctx.moveTo(from, level);
        ctx.lineTo(to, level);
        ctx.lineWidth = pitch + 1;
        ctx.stroke();
        if (index % 2 === 0) {
            const start = to + pitch + 5 + 9 * noise(seed + index * 4.1);
            const end = Math.min(start + 0.1 * width * noise(seed + index * 6.3), x + width - 2);
            if (end > start) {
                ctx.beginPath();
                ctx.moveTo(start, level);
                ctx.lineTo(end, level);
                ctx.lineWidth = Math.max(1, pitch - 0.8);
                ctx.stroke();
            }
        }
    }
}
