.pragma library

// The drawings of the star chart: stars, moons, the graduated ring and the cat.

// A number from 0 to 1 that depends only on `seed`.
function noise(seed) {
    const value = Math.sin(seed * 127.1 + 311.7) * 43758.5453;
    return value - Math.floor(value);
}

// The outline of a five-pointed star about (cx, cy), turned by `turn` radians.
function starPath(ctx, cx, cy, radius, turn) {
    ctx.beginPath();
    for (let point = 0; point < 10; point++) {
        const reach = point % 2 ? radius * 0.44 : radius;
        const angle = turn - Math.PI / 2 + point * Math.PI / 5;
        if (point)
            ctx.lineTo(cx + reach * Math.cos(angle), cy + reach * Math.sin(angle));
        else
            ctx.moveTo(cx + reach * Math.cos(angle), cy + reach * Math.sin(angle));
    }
    ctx.closePath();
}

// A star that fills the square of side `size`. A bright one is smaller, in a halo, with four
// fine rays out to the sides of the square.
function star(ctx, size, turn, tone, bright) {
    const centre = size / 2;
    if (!bright) {
        starPath(ctx, centre, centre, centre - 0.5, turn);
        ctx.fillStyle = tone;
        ctx.fill();
        return;
    }
    const halo = ctx.createRadialGradient(centre, centre, 0, centre, centre, centre);
    halo.addColorStop(0, Qt.rgba(tone.r, tone.g, tone.b, 0.42));
    halo.addColorStop(1, Qt.rgba(tone.r, tone.g, tone.b, 0));
    ctx.beginPath();
    ctx.arc(centre, centre, centre, 0, 2 * Math.PI);
    ctx.fillStyle = halo;
    ctx.fill();
    ctx.beginPath();
    for (let ray = 0; ray < 4; ray++) {
        const angle = turn + Math.PI / 4 + ray * Math.PI / 2;
        ctx.moveTo(centre + 0.5 * centre * Math.cos(angle), centre + 0.5 * centre * Math.sin(angle));
        ctx.lineTo(centre + centre * Math.cos(angle), centre + centre * Math.sin(angle));
    }
    ctx.lineWidth = 1;
    ctx.strokeStyle = Qt.rgba(tone.r, tone.g, tone.b, 0.8);
    ctx.stroke();
    starPath(ctx, centre, centre, 0.64 * centre, turn);
    ctx.fillStyle = tone;
    ctx.fill();
}

// A moon about (cx, cy): a dark disc rimmed in `rim`, lit from the right over `phase` of its
// width, from 0 for a new moon to 1 for a full one.
function moon(ctx, cx, cy, radius, phase, dark, lit, rim) {
    ctx.beginPath();
    ctx.arc(cx, cy, radius, 0, 2 * Math.PI);
    ctx.fillStyle = dark;
    ctx.fill();
    if (phase > 0) {
        // The lit limb, then the terminator back up: half an ellipse that crosses the disc.
        const bulge = (1 - 2 * phase) * radius;
        ctx.beginPath();
        ctx.arc(cx, cy, radius, -Math.PI / 2, Math.PI / 2);
        for (let step = 1; step <= 16; step++) {
            const angle = Math.PI / 2 - step * Math.PI / 16;
            ctx.lineTo(cx + bulge * Math.cos(angle), cy + radius * Math.sin(angle));
        }
        ctx.closePath();
        ctx.fillStyle = lit;
        ctx.fill();
    }
    ctx.beginPath();
    ctx.arc(cx, cy, radius, 0, 2 * Math.PI);
    ctx.lineWidth = 1;
    ctx.strokeStyle = rim;
    ctx.stroke();
}

// The flourish a chart maker signs a name with: a stroke that sags, then curls back in a loop.
function flourish(ctx, width, height, tone) {
    ctx.beginPath();
    ctx.moveTo(1, 0.3 * height);
    ctx.quadraticCurveTo(0.4 * width, 1.15 * height, 0.74 * width, 0.55 * height);
    ctx.bezierCurveTo(0.9 * width, 0.2 * height, 0.97 * width, 0.1 * height, 0.96 * width, 0.4 * height);
    ctx.bezierCurveTo(0.95 * width, 0.75 * height, 0.82 * width, 0.8 * height, 0.8 * width, 0.5 * height);
    ctx.lineWidth = 1;
    ctx.lineCap = "round";
    ctx.strokeStyle = tone;
    ctx.stroke();
}

// Strokes every segment of `segments`, a flat array of x1, y1, x2, y2, in one path.
function strokeAll(ctx, segments, tone, lineWidth) {
    ctx.beginPath();
    for (let at = 0; at < segments.length; at += 4) {
        ctx.moveTo(segments[at], segments[at + 1]);
        ctx.lineTo(segments[at + 2], segments[at + 3]);
    }
    ctx.lineWidth = lineWidth;
    ctx.strokeStyle = tone;
    ctx.stroke();
}

// The graduated ring of a planisphere about (cx, cy): a band of degree marks between two
// circles with the twelve hours in Roman numerals, the rays of the hours inside it down to a
// thinner circle, and a dotted circle further in.
function dial(ctx, cx, cy, radius, tone, font) {
    const faded = alpha => Qt.rgba(tone.r, tone.g, tone.b, alpha);
    const band = 0.095 * radius;
    const inner = radius - band;
    const circle = (reach, alpha) => {
        ctx.beginPath();
        ctx.arc(cx, cy, reach, 0, 2 * Math.PI);
        ctx.lineWidth = 1;
        ctx.strokeStyle = faded(alpha);
        ctx.stroke();
    };
    circle(radius, 0.8);
    circle(radius - 3, 0.35);
    circle(inner, 0.7);
    circle(0.75 * radius, 0.38);

    const marks = [];
    const rays = [];
    for (let degree = 0; degree < 360; degree++) {
        const cos = Math.cos(degree * Math.PI / 180);
        const sin = Math.sin(degree * Math.PI / 180);
        const depth = degree % 30 === 0 ? 0 : degree % 5 === 0 ? 0.3 * band : 0.17 * band;
        if (depth > 0)
            marks.push(cx + (radius - 3) * cos, cy + (radius - 3) * sin, cx + (radius - 3 - depth) * cos, cy + (radius - 3 - depth) * sin);
        if (degree % 30 === 15)
            rays.push(cx + 0.75 * radius * cos, cy + 0.75 * radius * sin, cx + inner * cos, cy + inner * sin);
    }
    strokeAll(ctx, marks, faded(0.7), 1);
    strokeAll(ctx, rays, faded(0.3), 1);

    ctx.beginPath();
    for (let dot = 0; dot < 120; dot++) {
        const angle = dot * Math.PI / 60;
        ctx.moveTo(cx + 0.56 * radius * Math.cos(angle), cy + 0.56 * radius * Math.sin(angle));
        ctx.arc(cx + 0.56 * radius * Math.cos(angle), cy + 0.56 * radius * Math.sin(angle), 0.7, 0, 2 * Math.PI);
    }
    ctx.fillStyle = faded(0.4);
    ctx.fill();

    const hours = ["XII", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI"];
    ctx.font = font;
    ctx.textAlign = "center";
    ctx.textBaseline = "middle";
    ctx.fillStyle = faded(0.85);
    for (let hour = 0; hour < 12; hour++) {
        ctx.save();
        ctx.translate(cx, cy);
        ctx.rotate(hour * Math.PI / 6);
        ctx.fillText(hours[hour], 0, -(radius - 0.56 * band));
        ctx.restore();
    }
}

// How far the fur of the cat reaches at `angle`, as a share of its radius: a ball, but for two
// low ears at the top left.
function furReach(angle) {
    const ear = centre => {
        let away = Math.abs(angle - centre) % (2 * Math.PI);
        away = Math.min(away, 2 * Math.PI - away);
        return Math.pow(Math.max(0, 1 - away / 0.3), 1.5);
    };
    return 1 + 0.17 * (ear(-2.45) + ear(-1.8));
}

// The point at `t` of the cubic curve through the control points `p` (eight numbers).
function curvePoint(p, t) {
    const u = 1 - t;
    const a = u * u * u, b = 3 * u * u * t, c = 3 * u * t * t, d = t * t * t;
    return [a * p[0] + b * p[2] + c * p[4] + d * p[6], a * p[1] + b * p[3] + c * p[5] + d * p[7]];
}

// The cat curled up in a ball of bristling fur about (cx, cy), without its eyes: fine hairs
// that stand out from the middle, paler towards the top left, two low ears, and the tail
// wrapped round the bottom, its tip to the left, under a dark crease. `tones` is
// { deep, mid, light, pale }.
function furBall(ctx, cx, cy, radius, tones) {
    ctx.beginPath();
    for (let step = 0; step < 90; step++) {
        const angle = step * Math.PI / 45;
        const reach = 0.88 * radius * furReach(angle);
        if (step)
            ctx.lineTo(cx + reach * Math.cos(angle), cy + reach * Math.sin(angle));
        else
            ctx.moveTo(cx + reach * Math.cos(angle), cy + reach * Math.sin(angle));
    }
    ctx.closePath();
    ctx.fillStyle = tones.mid;
    ctx.fill();

    const hairs = {
        deep: [],
        mid: [],
        light: [],
        pale: []
    };
    const coat = Math.round(radius * radius * 1.7);
    for (let hair = 0; hair < coat; hair++) {
        const angle = 2 * Math.PI * noise(hair * 1.7 + 3);
        const from = 0.84 * radius * Math.sqrt(noise(hair * 2.3 + 11));
        const heading = angle + 2.6 * (noise(hair * 3.1 + 5) - 0.5);
        const length = radius * (0.05 + 0.07 * noise(hair * 4.3 + 7));
        const x = cx + from * Math.cos(angle);
        const y = cy + from * Math.sin(angle);
        // Lit from the top left.
        const shade = noise(hair * 5.9 + 1) - 0.2 * (x - cx + y - cy) / radius;
        const lot = shade > 0.97 ? hairs.pale : shade > 0.68 ? hairs.light : shade < 0.34 ? hairs.deep : null;
        if (lot)
            lot.push(x, y, x + length * Math.cos(heading), y + length * Math.sin(heading));
    }

    // The bristles that stand out all round, longer over the ears.
    const rim = Math.round(radius * 14);
    for (let hair = 0; hair < rim; hair++) {
        const angle = 2 * Math.PI * (hair + noise(hair * 1.3 + 2)) / rim;
        const heading = angle + 0.45 * (noise(hair * 2.9 + 4) - 0.5);
        const from = radius * (0.78 + 0.1 * noise(hair * 3.7 + 6));
        const to = radius * furReach(angle) * (0.92 + 0.13 * noise(hair * 4.1 + 8));
        const x = cx + from * Math.cos(angle);
        const y = cy + from * Math.sin(angle);
        const lot = hair % 6 === 0 ? hairs.deep : hair % 6 === 5 || hair % 6 === 3 ? hairs.light : hairs.mid;
        lot.push(x, y, x + (to - from) * Math.cos(heading), y + (to - from) * Math.sin(heading));
    }

    const weight = Math.max(0.6, radius * 0.016);
    ctx.lineCap = "round";
    strokeAll(ctx, hairs.mid, tones.mid, weight);
    strokeAll(ctx, hairs.deep, tones.deep, weight);
    strokeAll(ctx, hairs.light, tones.light, weight);
    strokeAll(ctx, hairs.pale, tones.pale, weight);

    // The crease over the tail runs from the right side to the tip of the tail and round it;
    // a shorter one under the ears marks the head. Each is a soft shadow with dark hairs
    // hanging from it, and paler hairs stand on the tail just under the first.
    const crease = [];
    const ridge = [];
    const along = (curve, count, seed, lit) => {
        ctx.beginPath();
        ctx.moveTo(cx + radius * curve[0], cy + radius * curve[1]);
        ctx.bezierCurveTo(cx + radius * curve[2], cy + radius * curve[3], cx + radius * curve[4], cy + radius * curve[5], cx + radius * curve[6], cy + radius * curve[7]);
        ctx.lineWidth = 0.07 * radius;
        ctx.strokeStyle = Qt.rgba(0, 0, 0, 0.16);
        ctx.stroke();
        for (let hair = 0; hair < count; hair++) {
            const t = (hair + noise(hair * 1.9 + seed)) / count;
            const at = curvePoint(curve, t);
            const next = curvePoint(curve, t + 0.01);
            const down = Math.atan2(next[1] - at[1], next[0] - at[0]) - Math.PI / 2;
            const heading = down + 1.3 * (noise(hair * 2.7 + seed) - 0.5);
            const length = radius * (0.05 + 0.06 * noise(hair * 3.3 + seed));
            const x = cx + radius * (at[0] + 0.04 * (noise(hair * 4.9 + seed) - 0.5));
            const y = cy + radius * (at[1] + 0.04 * (noise(hair * 5.3 + seed) - 0.5));
            crease.push(x, y, x + length * Math.cos(heading), y + length * Math.sin(heading));
            if (lit)
                ridge.push(x + 0.12 * radius * Math.cos(down), y + 0.12 * radius * Math.sin(down), x + 0.12 * radius * Math.cos(down) + length * Math.cos(heading + 0.5), y + 0.12 * radius * Math.sin(down) + length * Math.sin(heading + 0.5));
        }
    };
    along([-0.48, 0.44, -0.15, 0.14, 0.35, 0.42, 0.86, 0.14], Math.round(radius * 1.3), 21, true);
    along([-0.36, 0.84, -0.6, 0.8, -0.66, 0.56, -0.48, 0.44], Math.round(radius * 0.5), 29, false);
    if (radius > 20)
        along([0.12, -0.5, -0.1, -0.58, -0.3, -0.6, -0.5, -0.5], Math.round(radius * 0.35), 37, false);
    strokeAll(ctx, crease, tones.deep, weight);
    strokeAll(ctx, ridge, tones.pale, weight);
}
