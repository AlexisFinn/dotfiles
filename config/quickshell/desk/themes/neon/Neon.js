.pragma library

// Drawings of the neon theme, for the 2D context of a Canvas. Colours are QML colours.

function noise(n) {
    const value = Math.sin(n * 127.1 + 311.7) * 43758.5453;
    return value - Math.floor(value);
}

function faded(color, alpha) {
    return Qt.rgba(color.r, color.g, color.b, alpha);
}

function roundedRect(ctx, x, y, w, h, r) {
    ctx.beginPath();
    ctx.moveTo(x + r, y);
    ctx.lineTo(x + w - r, y);
    ctx.arcTo(x + w, y, x + w, y + r, r);
    ctx.lineTo(x + w, y + h - r);
    ctx.arcTo(x + w, y + h, x + w - r, y + h, r);
    ctx.lineTo(x + r, y + h);
    ctx.arcTo(x, y + h, x, y + h - r, r);
    ctx.lineTo(x, y + r);
    ctx.arcTo(x, y, x + r, y, r);
    ctx.closePath();
}

// A lit tube along the path that `trace(ctx)` lays: its halo as wider and fainter strokes under
// the glass, `width` thick, and its white-hot heart.
function tube(ctx, trace, width, color, hot) {
    ctx.lineCap = "round";
    ctx.lineJoin = "round";
    const layers = [[5.2, 0.07], [3.6, 0.12], [2.3, 0.22], [1, 1]];
    for (let index = 0; index < layers.length; index++) {
        ctx.beginPath();
        trace(ctx);
        ctx.lineWidth = width * layers[index][0];
        ctx.strokeStyle = faded(color, layers[index][1]);
        ctx.stroke();
    }
    ctx.beginPath();
    trace(ctx);
    ctx.lineWidth = width * 0.4;
    ctx.strokeStyle = hot;
    ctx.stroke();
}

// The same tube without current: grey glass with a thin glint.
function deadTube(ctx, trace, width, glass) {
    ctx.lineCap = "round";
    ctx.lineJoin = "round";
    ctx.beginPath();
    trace(ctx);
    ctx.lineWidth = width;
    ctx.strokeStyle = glass;
    ctx.stroke();
    ctx.beginPath();
    trace(ctx);
    ctx.lineWidth = width * 0.3;
    ctx.strokeStyle = Qt.rgba(1, 1, 1, 0.16);
    ctx.stroke();
}

// Invented signs, each a few strokes in a unit box: "l" a broken line through the points that
// follow, "a" an arc about a centre with its radius and its two angles.
const glyphs = [
    [["l", 0.2, 0.05, 0.2, 0.95], ["l", 0.2, 0.2, 0.86, 0.2], ["l", 0.2, 0.5, 0.6, 0.5, 0.6, 0.7], ["a", 0.76, 0.84, 0.12, 0, 6.2832]],
    [["l", 0.1, 0.1, 0.9, 0.1, 0.24, 0.58, 0.9, 0.58], ["l", 0.52, 0.74, 0.52, 0.96], ["l", 0.1, 0.86, 0.3, 0.86]],
    [["l", 0.86, 0.08, 0.14, 0.08, 0.14, 0.92, 0.86, 0.92], ["l", 0.4, 0.3, 0.9, 0.68], ["a", 0.66, 0.26, 0.07, 0, 6.2832]],
    [["a", 0.5, 0.42, 0.36, 3.1416, 6.2832], ["l", 0.14, 0.42, 0.14, 0.95], ["l", 0.5, 0.3, 0.5, 0.95], ["l", 0.86, 0.42, 0.86, 0.72], ["l", 0.68, 0.95, 0.95, 0.95]],
    [["l", 0.08, 0.32, 0.5, 0.05, 0.92, 0.32], ["l", 0.24, 0.5, 0.76, 0.5], ["a", 0.56, 0.78, 0.17, 0, 6.2832], ["l", 0.06, 0.96, 0.26, 0.96]],
    [["l", 0.14, 0.06, 0.14, 0.6, 0.5, 0.94, 0.86, 0.6, 0.86, 0.06], ["l", 0.5, 0.06, 0.5, 0.56], ["l", 0.3, 0.3, 0.7, 0.3]]
];

// Lays the strokes of sign `which` in the box at (x, y), `w` by `h`.
function traceGlyph(ctx, which, x, y, w, h) {
    const strokes = glyphs[which % glyphs.length];
    for (let index = 0; index < strokes.length; index++) {
        const stroke = strokes[index];
        if (stroke[0] === "a") {
            const r = stroke[3] * Math.min(w, h);
            const cx = x + stroke[1] * w;
            const cy = y + stroke[2] * h;
            ctx.moveTo(cx + r * Math.cos(stroke[4]), cy + r * Math.sin(stroke[4]));
            ctx.arc(cx, cy, r, stroke[4], stroke[5]);
        } else {
            ctx.moveTo(x + stroke[1] * w, y + stroke[2] * h);
            for (let at = 3; at < stroke.length; at += 2)
                ctx.lineTo(x + stroke[at] * w, y + stroke[at + 1] * h);
        }
    }
}

// The wear of a metal casing `w` by `h`: hatching in light and in shade as on a painting in
// thick strokes, streaks of rust under its top edge and a rivet in each corner.
function patina(ctx, w, h, seed, light, rust) {
    const count = Math.round(w * h / 1100);
    for (let pass = 0; pass < 2; pass++) {
        ctx.beginPath();
        for (let index = pass; index < count; index += 2) {
            const x = w * noise(seed + index * 1.7);
            const y = h * noise(seed + index * 2.9 + 5);
            const reach = 6 + 12 * noise(seed + index * 0.61);
            const lean = 0.5 + 0.5 * noise(seed + index * 3.3);
            ctx.moveTo(x, y);
            ctx.lineTo(x + reach * lean, y + reach);
        }
        ctx.lineWidth = 1.2;
        ctx.strokeStyle = pass ? Qt.rgba(0, 0, 0, 0.3) : faded(light, 0.16);
        ctx.stroke();
    }

    const streaks = Math.max(2, Math.round(w / 70));
    for (let index = 0; index < streaks; index++) {
        const x = 12 + (w - 24) * noise(seed + index * 7.7);
        const drop = 14 + (h * 0.3 - 14) * noise(seed + index * 4.1) * noise(seed + index);
        const fade = ctx.createLinearGradient(0, 2, 0, 2 + drop);
        fade.addColorStop(0, faded(rust, 0.5));
        fade.addColorStop(1, faded(rust, 0));
        ctx.fillStyle = fade;
        ctx.fillRect(x, 2, 2 + 3 * noise(seed + index * 9.3), drop);
    }

    const inset = 9;
    for (let index = 0; index < 4; index++) {
        const x = index % 2 ? w - inset : inset;
        const y = index < 2 ? inset : h - inset;
        ctx.beginPath();
        ctx.arc(x, y, 2.6, 0, 2 * Math.PI);
        ctx.fillStyle = Qt.rgba(0, 0, 0, 0.55);
        ctx.fill();
        ctx.beginPath();
        ctx.arc(x - 0.6, y - 0.6, 1.5, 0, 2 * Math.PI);
        ctx.fillStyle = faded(light, 0.8);
        ctx.fill();
    }
}

// A flat oval of `color` about (cx, cy), `rx` by `ry`, `alpha` strong in its middle and fading
// to nothing at its edge.
function sheen(ctx, cx, cy, rx, ry, color, alpha) {
    ctx.save();
    ctx.translate(cx, cy);
    ctx.scale(1, ry / rx);
    const fade = ctx.createRadialGradient(0, 0, 0, 0, 0, rx);
    fade.addColorStop(0, faded(color, alpha));
    fade.addColorStop(0.55, faded(color, alpha * 0.45));
    fade.addColorStop(1, faded(color, 0));
    ctx.fillStyle = fade;
    ctx.beginPath();
    ctx.arc(0, 0, rx, 0, 2 * Math.PI);
    ctx.fill();
    ctx.restore();
}

// Wet paving `w` by `h`: the dark of the water where it lies.
function pools(ctx, w, h) {
    const black = Qt.rgba(0, 0, 0, 1);
    sheen(ctx, w * 0.5, h * 0.55, w * 0.5, h * 0.48, black, 0.6);
    sheen(ctx, w * 0.28, h * 0.6, w * 0.26, h * 0.36, black, 0.4);
    sheen(ctx, w * 0.74, h * 0.5, w * 0.24, h * 0.4, black, 0.4);
}

// What that paving reflects of a sign above it: a pool of each light, streaked with brighter
// strokes, and cut by the joints of the stones. `lights` are [where along the width, how wide
// a share of it, colour].
function reflection(ctx, w, h, lights) {
    ctx.lineCap = "round";
    for (let which = 0; which < lights.length; which++) {
        const centre = lights[which][0] * w;
        const spread = lights[which][1] * w;
        const color = lights[which][2];
        sheen(ctx, centre, h * 0.52, spread * 1.5, h * 0.44, color, 0.42);
        ctx.beginPath();
        for (let index = 0; index < 16; index++) {
            const seed = which * 91 + index * 3.7;
            const off = (noise(seed) + noise(seed + 1) - 1) * spread;
            const y = h * (0.24 + 0.56 * noise(seed + 2));
            const reach = 10 + 30 * noise(seed + 3);
            ctx.moveTo(centre + off - reach / 2, y);
            ctx.lineTo(centre + off + reach / 2, y);
        }
        ctx.lineWidth = 1.6;
        ctx.strokeStyle = faded(Qt.lighter(color, 1.3), 0.5);
        ctx.stroke();
    }

    // The joints: courses that run across, further apart towards the front, and the short
    // joints between the stones of a course, shifted from one course to the next.
    ctx.beginPath();
    let y = h * 0.08;
    let course = 0;
    while (y < h) {
        const depth = 7 + 12 * y / h;
        ctx.moveTo(0, y);
        ctx.quadraticCurveTo(w / 2, y + 3, w, y);
        const stone = depth * 3.4;
        for (let x = stone * noise(course * 2.3); x < w; x += stone * (0.8 + 0.4 * noise(course * 7.1 + x)))  {
            ctx.moveTo(x, y + 1);
            ctx.lineTo(x + (x - w / 2) * 0.04, y + depth);
        }
        y += depth;
        course++;
    }
    ctx.lineWidth = 1.5;
    ctx.strokeStyle = Qt.rgba(0, 0, 0, 0.5);
    ctx.stroke();
}

// A cable slung along the x axis from `from` to `to` at `level`, hanging `sag` lower between
// its ties, which stand every `span` or so.
function slack(ctx, from, to, level, span, sag, color) {
    ctx.beginPath();
    ctx.moveTo(from, level);
    let x = from;
    let index = 0;
    while (x < to) {
        const next = Math.min(to, x + span * (0.7 + 0.6 * noise(index * 3.1 + 2)));
        const drop = sag * (0.6 + 0.8 * noise(index * 5.7 + 1)) * Math.min(1, (next - x) / span);
        ctx.quadraticCurveTo((x + next) / 2, level + 2 * drop, next, level);
        x = next;
        index++;
    }
    ctx.lineWidth = 1.2;
    ctx.strokeStyle = color;
    ctx.stroke();
}
