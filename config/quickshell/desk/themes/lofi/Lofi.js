.pragma library

// Drawing of the night-desk motifs on a canvas context: a string of fairy lights, cards, the
// keyboard of a laptop, candles, the digits of a flip clock and a cat seen from behind. Shapes are flat, shaded in two tones, with
// no outline.

function faded(color, alpha) {
    return Qt.rgba(color.r, color.g, color.b, alpha);
}

// A round bulb. Lit, it glows in `color` over a soft halo; unlit, it is a dull bead.
function bulb(ctx, x, y, radius, lit, color, deep, halo) {
    if (lit && halo > 0) {
        const reach = radius * 3.2;
        const glow = ctx.createRadialGradient(x, y, radius * 0.6, x, y, reach);
        glow.addColorStop(0, faded(color, 0.42 * halo));
        glow.addColorStop(1, faded(color, 0));
        ctx.beginPath();
        ctx.arc(x, y, reach, 0, 2 * Math.PI);
        ctx.fillStyle = glow;
        ctx.fill();
    }
    const body = ctx.createRadialGradient(x - radius * 0.35, y - radius * 0.4, radius * 0.1, x, y, radius);
    body.addColorStop(0, lit ? Qt.lighter(color, 1.18) : Qt.lighter(color, 1.25));
    body.addColorStop(0.55, color);
    body.addColorStop(1, deep);
    ctx.beginPath();
    ctx.arc(x, y, radius, 0, 2 * Math.PI);
    ctx.fillStyle = body;
    ctx.fill();
}

// The height of a loose wire at the abscissa `s` of a span of the given length: two slow waves,
// flattened towards both ends.
function meander(s, length, amplitude) {
    const ends = Math.min(1, s / 26, (length - s) / 26);
    const ease = ends * ends * (3 - 2 * ends);
    return ease * amplitude * (Math.sin(s / 31 + 0.6) * 0.65 + Math.sin(s / 13.5 + 2.1) * 0.35);
}

// A string of lights lying loose from (x0, y) to (x1, y): a thin wire and a lit bulb on it
// every `gap` or so. `o`: { amplitude, gap, radius, wire, color, deep }.
function string(ctx, x0, x1, y, o) {
    const length = x1 - x0;
    ctx.beginPath();
    for (let s = 0; s <= length; s += 2) {
        const py = y + meander(s, length, o.amplitude);
        if (s === 0)
            ctx.moveTo(x0, py);
        else
            ctx.lineTo(x0 + s, py);
    }
    ctx.lineWidth = 1;
    ctx.strokeStyle = o.wire;
    ctx.stroke();

    const count = Math.max(1, Math.round(length / o.gap));
    for (let index = 0; index < count; index++) {
        // Bulbs keep clear of both ends and are a little uneven in place and size.
        const s = (index + 0.5 + 0.16 * Math.sin(index * 2.4)) * length / count;
        const radius = o.radius * (1 + 0.14 * Math.sin(index * 1.7 + 1));
        bulb(ctx, x0 + s, y + meander(s, length, o.amplitude), radius, true, o.color, o.deep, 1);
    }
}

// A string of lights hung in swags between pins set `span` apart from (x0, y) to (x1, y), a
// bulb at the bottom of each swag and a smaller one beside each pin.
function swags(ctx, x0, x1, y, o) {
    const count = Math.max(1, Math.round((x1 - x0) / o.span));
    const span = (x1 - x0) / count;
    ctx.beginPath();
    ctx.moveTo(x0, y);
    for (let index = 0; index < count; index++)
        ctx.quadraticCurveTo(x0 + (index + 0.5) * span, y + 2 * o.sag, x0 + (index + 1) * span, y);
    ctx.lineWidth = 1;
    ctx.strokeStyle = o.wire;
    ctx.stroke();
    const drop = t => 4 * o.sag * t * (1 - t);
    for (let index = 0; index < count; index++) {
        const left = x0 + index * span;
        bulb(ctx, left + 0.5 * span, y + drop(0.5), o.radius, true, o.color, o.deep, 1);
        bulb(ctx, left + 0.2 * span, y + drop(0.2), o.radius * 0.72, true, o.color, o.deep, 0.8);
        bulb(ctx, left + 0.8 * span, y + drop(0.8), o.radius * 0.72, true, o.color, o.deep, 0.8);
    }
    for (let index = 0; index <= count; index++) {
        ctx.beginPath();
        ctx.arc(x0 + index * span, y, 1.6, 0, 2 * Math.PI);
        ctx.fillStyle = o.pin;
        ctx.fill();
    }
}

function roundedRect(ctx, x, y, width, height, radius) {
    ctx.beginPath();
    ctx.moveTo(x + radius, y);
    ctx.arcTo(x + width, y, x + width, y + height, radius);
    ctx.arcTo(x + width, y + height, x, y + height, radius);
    ctx.arcTo(x, y + height, x, y, radius);
    ctx.arcTo(x, y, x + width, y, radius);
    ctx.closePath();
}

// A card: a dark pane with a keyline, its top edge catching the light, over its shadow. A lamp
// at (lampX, lampY) washes it with `tint` as far as `reach`, and `ring` haloes its rim in `tint`.
// `o`: { radius, fill, edge, light, tint, lampX, lampY, reach, wash, ring }; `wash` and `ring`
// are strengths from 0 to 1.
function pane(ctx, x, y, width, height, o) {
    const trace = () => roundedRect(ctx, x, y, width, height, o.radius);
    ctx.save();
    ctx.translate(1, 3);
    trace();
    ctx.fillStyle = Qt.rgba(0, 0, 0, 0.3);
    ctx.fill();
    ctx.restore();
    if (o.ring > 0) {
        for (const [spread, strength] of [[10, 0.1], [6, 0.16], [3, 0.26]]) {
            trace();
            ctx.lineWidth = spread;
            ctx.strokeStyle = faded(o.tint, strength * o.ring);
            ctx.stroke();
        }
    }
    trace();
    ctx.fillStyle = o.fill;
    ctx.fill();
    if (o.reach > 0 && o.wash > 0) {
        ctx.save();
        trace();
        ctx.clip();
        const light = ctx.createRadialGradient(o.lampX, o.lampY, 0, o.lampX, o.lampY, o.reach);
        light.addColorStop(0, faded(o.tint, o.wash));
        light.addColorStop(1, faded(o.tint, 0));
        ctx.fillStyle = light;
        ctx.fillRect(x, y, width, height);
        ctx.restore();
    }
    roundedRect(ctx, x + 0.5, y + 0.5, width - 1, height - 1, o.radius - 0.5);
    ctx.lineWidth = 1;
    ctx.strokeStyle = o.edge;
    ctx.stroke();
    ctx.beginPath();
    ctx.moveTo(x + o.radius, y + 1.5);
    ctx.lineTo(x + width - o.radius, y + 1.5);
    ctx.strokeStyle = o.light;
    ctx.stroke();
}

// Where a point on a table shows when it lies `depth` nearer than a line drawn across the view,
// to an eye `eye` away that looks down on the table by `tilt` radians: `drop` below the line,
// and `scale` times as large as on it.
function ahead(depth, tilt, eye) {
    const scale = eye / (eye - depth * Math.cos(tilt));
    return {
        drop: depth * Math.sin(tilt) * scale,
        scale
    };
}

// The lower half of an open laptop, seen from the front and a little above: the keyboard deck,
// `width` wide at its hinge centred on (cx, y), lying `depth` towards the eye, then its front
// edge, `lip` thick, over its shadow. The screen above washes the deck with `light`.
// `o`: { width, depth, tilt, eye, lip, shell, edge, well, key, pad, light }.
function deck(ctx, cx, y, o) {
    // `across` and `along` run from 0 to 1 over the deck, from the left and from the hinge.
    const patch = (across0, along0, across1, along1, color) => {
        const far = ahead(along0 * o.depth, o.tilt, o.eye);
        const near = ahead(along1 * o.depth, o.tilt, o.eye);
        ctx.beginPath();
        ctx.moveTo(cx + (across0 - 0.5) * o.width * far.scale, y + far.drop);
        ctx.lineTo(cx + (across1 - 0.5) * o.width * far.scale, y + far.drop);
        ctx.lineTo(cx + (across1 - 0.5) * o.width * near.scale, y + near.drop);
        ctx.lineTo(cx + (across0 - 0.5) * o.width * near.scale, y + near.drop);
        ctx.closePath();
        ctx.fillStyle = color;
        ctx.fill();
    };
    const front = ahead(o.depth, o.tilt, o.eye);
    const half = o.width * front.scale / 2;
    const edge = y + front.drop;
    const corner = 7;

    roundedRect(ctx, cx - half + 5, edge + 2, 2 * half - 10, o.lip + 4, corner);
    ctx.fillStyle = Qt.rgba(0, 0, 0, 0.32);
    ctx.fill();

    ctx.beginPath();
    ctx.moveTo(cx - half, edge - 1);
    ctx.lineTo(cx + half, edge - 1);
    ctx.arcTo(cx + half, edge + o.lip, cx + half - corner, edge + o.lip, corner);
    ctx.arcTo(cx - half, edge + o.lip, cx - half, edge + o.lip - corner, corner);
    ctx.closePath();
    ctx.fillStyle = o.edge;
    ctx.fill();
    // The notch that opens the lid.
    roundedRect(ctx, cx - 44, edge - 2, 88, 6, 2.5);
    ctx.fillStyle = o.well;
    ctx.fill();

    patch(0, 0, 1, 1, o.shell);
    const wash = ctx.createLinearGradient(0, y, 0, edge);
    wash.addColorStop(0, faded(o.light, 0.2));
    wash.addColorStop(1, faded(o.light, 0));
    patch(0, 0, 1, 1, wash);
    patch(0.1, 0, 0.9, 0.035, o.edge);

    // The keys, in their well: five rows of fourteen, the space bar in the last one.
    const rows = 5, columns = 14;
    const left = 0.06, right = 0.94, back = 0.1, fore = 0.6;
    patch(left - 0.012, back - 0.02, right + 0.012, fore + 0.02, o.well);
    const pitch = (right - left) / columns, gap = 0.008;
    const stride = (fore - back) / rows, between = 0.02;
    for (let row = 0; row < rows; row++) {
        const along = back + row * stride;
        for (let column = 0; column < columns; column++) {
            const span = row === rows - 1 && column === 4 ? 6 : 1;
            patch(left + column * pitch + gap / 2, along + between / 2, left + (column + span) * pitch - gap / 2, along + stride - between / 2, o.key);
            column += span - 1;
        }
    }

    patch(0.39, 0.68, 0.61, 0.95, o.pad);
}

// A string of `count` bulbs from (x0, y) to (x1, y) read as a level: the first `lit` are
// alight, the others dull beads, and the last one burns in the `over` tones when `boosted`.
// `o`: { amplitude, radius, wire, color, deep, unlit, unlitDeep, over, overDeep }.
function meter(ctx, x0, x1, y, count, lit, boosted, o) {
    const length = x1 - x0;
    ctx.beginPath();
    for (let s = 0; s <= length; s += 2) {
        const py = y + meander(s, length, o.amplitude);
        if (s === 0)
            ctx.moveTo(x0, py);
        else
            ctx.lineTo(x0 + s, py);
    }
    ctx.lineWidth = 1;
    ctx.strokeStyle = o.wire;
    ctx.stroke();
    for (let index = 0; index < count; index++) {
        const s = (index + 0.5) * length / count;
        const py = y + meander(s, length, o.amplitude);
        if (index >= lit)
            bulb(ctx, x0 + s, py, o.radius - 0.6, false, o.unlit, o.unlitDeep, 0);
        else if (boosted && index === count - 1)
            bulb(ctx, x0 + s, py, o.radius, true, o.over, o.overDeep, 1);
        else
            // The head of the lit run glows more than the bulbs behind it.
            bulb(ctx, x0 + s, py, o.radius, true, o.color, o.deep, index === lit - 1 ? 1 : 0.55);
    }
}

// A pillar candle standing on a saucer, centred on `cx`, its foot at `bottom`. `left` is the
// share of wax that remains: the candle is `full` tall when whole, and a faint ghost shows what
// has burnt. `o`: { width, full, wax, shade, ghost, saucer, wick, flame, flameCore, lit }.
function candle(ctx, cx, bottom, left, o) {
    const half = o.width / 2;
    const stub = 4;
    const height = stub + (o.full - stub) * Math.min(Math.max(left, 0), 1);
    const top = bottom - height;

    roundedRect(ctx, cx - half, bottom - o.full, o.width, o.full, 2);
    ctx.fillStyle = o.ghost;
    ctx.fill();

    const glow = ctx.createRadialGradient(cx, top - 6, 1, cx, top - 6, 13);
    glow.addColorStop(0, faded(o.flame, 0.4));
    glow.addColorStop(1, faded(o.flame, 0));
    ctx.beginPath();
    ctx.arc(cx, top - 6, 13, 0, 2 * Math.PI);
    ctx.fillStyle = glow;
    ctx.fill();

    roundedRect(ctx, cx - half, top, o.width, height, 2);
    ctx.fillStyle = o.wax;
    ctx.fill();
    // The side away from the window is in shade, and a run of wax hangs from the rim.
    ctx.save();
    roundedRect(ctx, cx - half, top, o.width, height, 2);
    ctx.clip();
    ctx.fillStyle = o.shade;
    ctx.fillRect(cx + half * 0.25, top, half, height);
    ctx.restore();
    if (height > 9) {
        roundedRect(ctx, cx - half - 0.6, top + 1, 2.6, Math.min(6, height - 5), 1.3);
        ctx.fillStyle = o.wax;
        ctx.fill();
    }

    ctx.beginPath();
    ctx.ellipse(cx - half - 4, bottom - 1.2, o.width + 8, 3.2);
    ctx.fillStyle = o.saucer;
    ctx.fill();

    ctx.beginPath();
    ctx.moveTo(cx, top);
    ctx.lineTo(cx, top - 2.5);
    ctx.lineWidth = 1;
    ctx.strokeStyle = o.wick;
    ctx.stroke();

    const tip = top - 10.5;
    const flame = (width, base, peak, color) => {
        ctx.beginPath();
        ctx.moveTo(cx, peak);
        ctx.bezierCurveTo(cx + width, peak + (base - peak) * 0.55, cx + width, base, cx, base);
        ctx.bezierCurveTo(cx - width, base, cx - width, peak + (base - peak) * 0.55, cx, peak);
        ctx.fillStyle = color;
        ctx.fill();
    };
    flame(3.1, top - 1.5, tip, o.flame);
    flame(1.5, top - 2, tip + 3.5, o.flameCore);
}

// The centre line of the digit `digit` in a box one unit wide and two tall, as a list of
// strokes; each stroke is a list of ["M" | "L", x, y] and ["A", cx, cy, start, end,
// anticlockwise] steps, every arc having a radius of half a unit.
function digitStrokes(digit) {
    const PI = Math.PI;
    switch (digit) {
    case "0":
        return [[["A", 0.5, 0.5, PI, 2 * PI, false], ["L", 1, 1.5], ["A", 0.5, 1.5, 0, PI, false], ["L", 0, 0.5]]];
    case "1":
        return [[["M", 0.14, 0.5], ["L", 0.62, 0], ["L", 0.62, 2]]];
    case "2":
        return [[["A", 0.5, 0.5, PI, 2 * PI + 0.6, false], ["L", 0, 2], ["L", 1, 2]]];
    case "3":
        return [[["A", 0.5, 0.5, PI + 0.35, 2.5 * PI, false]], [["A", 0.5, 1.5, -PI / 2, PI - 0.35, false]]];
    case "4":
        return [[["M", 0.76, 2], ["L", 0.76, 0], ["L", 0, 1.4], ["L", 1, 1.4]]];
    case "5":
        return [[["M", 0.94, 0], ["L", 0.16, 0], ["L", 0.146, 1.096], ["A", 0.5, 1.45, -0.75 * PI, PI - 0.35, false]]];
    case "6":
        return [[["A", 0.5, 0.5, -0.5, PI, true], ["L", 0, 1.5], ["A", 0.5, 1.5, PI, -PI, true]]];
    case "7":
        return [[["M", 0, 0], ["L", 1, 0], ["L", 0.36, 2]]];
    case "8":
        return [[["A", 0.5, 0.5, 0, 2 * PI, false]], [["A", 0.5, 1.5, 0, 2 * PI, false]]];
    case "9":
        return [[["A", 0.5, 1.5, PI - 0.5, 0, true], ["L", 1, 0.5], ["A", 0.5, 0.5, 0, 2 * PI, true]]];
    }
    return [];
}

// Traces the digit with round strokes `weight` wide in the box (x, y, width, 2 × width −
// weight): the box is the outer bound of the strokes.
function strokeDigit(ctx, digit, x, y, width, weight, color) {
    const unit = width - weight;
    const ox = x + weight / 2, oy = y + weight / 2;
    ctx.lineWidth = weight;
    ctx.lineCap = "round";
    ctx.lineJoin = "round";
    ctx.strokeStyle = color;
    for (const stroke of digitStrokes(digit)) {
        ctx.beginPath();
        for (const step of stroke) {
            if (step[0] === "M")
                ctx.moveTo(ox + step[1] * unit, oy + step[2] * unit);
            else if (step[0] === "L")
                ctx.lineTo(ox + step[1] * unit, oy + step[2] * unit);
            else
                ctx.arc(ox + step[1] * unit, oy + step[2] * unit, unit / 2, step[3], step[4], step[5]);
        }
        ctx.stroke();
    }
}

// A cat sitting with its back turned, in a box 30 wide: ears at the top, its seat at `seat`,
// its tail hanging `drop` below the seat, then trailing `trail` to the right.
function cat(ctx, x, seat, drop, trail, fur, furLight) {
    const top = seat - 31;
    const body = () => {
        ctx.beginPath();
        // Left ear, crown, right ear.
        ctx.moveTo(x + 8.6, top + 9);
        ctx.lineTo(x + 9.6, top + 0.6);
        ctx.lineTo(x + 14, top + 4.4);
        ctx.lineTo(x + 16.4, top + 4.4);
        ctx.lineTo(x + 20.6, top + 0.6);
        ctx.lineTo(x + 21.6, top + 9);
        // Right cheek, shoulder and haunch, down to the seat.
        ctx.bezierCurveTo(x + 22.4, top + 12.5, x + 20.5, top + 14.5, x + 19.6, top + 15.5);
        ctx.bezierCurveTo(x + 25.5, top + 19, x + 27.5, top + 26, x + 26.5, top + 31);
        ctx.lineTo(x + 3.5, top + 31);
        ctx.bezierCurveTo(x + 2.5, top + 26, x + 4.5, top + 19, x + 10.4, top + 15.5);
        ctx.bezierCurveTo(x + 9.5, top + 14.5, x + 7.8, top + 12.5, x + 8.6, top + 9);
        ctx.closePath();
    };
    ctx.beginPath();
    ctx.moveTo(x + 21, seat - 3);
    ctx.bezierCurveTo(x + 21, seat + drop * 1.3, x + 26, seat + drop, x + 30 + trail * 0.45, seat + drop);
    ctx.quadraticCurveTo(x + 30 + trail * 0.85, seat + drop, x + 30 + trail, seat + drop - 2.5);
    ctx.lineWidth = 3;
    ctx.lineCap = "round";
    ctx.strokeStyle = fur;
    ctx.stroke();

    body();
    ctx.fillStyle = fur;
    ctx.fill();
    // The light from the window catches its right flank.
    ctx.save();
    body();
    ctx.clip();
    ctx.beginPath();
    ctx.ellipse(x + 19.5, top + 2, 16, 40);
    ctx.fillStyle = furLight;
    ctx.fill();
    ctx.beginPath();
    ctx.ellipse(x + 2, top - 2, 21.5, 44);
    ctx.fillStyle = fur;
    ctx.fill();
    ctx.restore();
}
