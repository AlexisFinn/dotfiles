.pragma library

// The drawings of the print, each made of flat fills inside an ink line. Curves are given as a
// start point followed by cubic segments `[c1x, c1y, c2x, c2y, x, y]`.

function noise(i) {
    const v = Math.sin(i * 127.1 + 311.7) * 43758.5453;
    return v - Math.floor(v);
}

function scaled(curve, w, h) {
    return curve.map(part => part.map((value, i) => value * (i % 2 === 0 ? w : h)));
}

// The points of a curve, `per` of them for each segment after the start.
function points(curve, per) {
    const out = [curve[0]];
    let x0 = curve[0][0];
    let y0 = curve[0][1];
    for (let i = 1; i < curve.length; i++) {
        const s = curve[i];
        for (let k = 1; k <= per; k++) {
            const t = k / per;
            const u = 1 - t;
            out.push([u * u * u * x0 + 3 * u * u * t * s[0] + 3 * u * t * t * s[2] + t * t * t * s[4], u * u * u * y0 + 3 * u * u * t * s[1] + 3 * u * t * t * s[3] + t * t * t * s[5]]);
        }
        x0 = s[4];
        y0 = s[5];
    }
    return out;
}

function between(a, b, k) {
    return a.map((p, i) => [p[0] + (b[i][0] - p[0]) * k, p[1] + (b[i][1] - p[1]) * k]);
}

function polygon(ctx, forward, backward) {
    ctx.beginPath();
    ctx.moveTo(forward[0][0], forward[0][1]);
    for (let i = 1; i < forward.length; i++)
        ctx.lineTo(forward[i][0], forward[i][1]);
    for (let i = backward.length - 1; i >= 0; i--)
        ctx.lineTo(backward[i][0], backward[i][1]);
    ctx.closePath();
}

// A finger of foam rooted at (x, y), reaching `length` along `angle` and hooked at its end.
function claw(ctx, x, y, angle, length, o) {
    const b = length * 0.3;
    ctx.save();
    ctx.translate(x, y);
    ctx.rotate(angle);
    ctx.beginPath();
    ctx.moveTo(-b * 0.3, -b * 0.55);
    ctx.bezierCurveTo(length * 0.5, -b * 1.1, length * 0.98, -b * 0.6, length, b * 1.5);
    ctx.bezierCurveTo(length * 0.86, b * 0.5, length * 0.5, b * 0.45, -b * 0.3, b * 0.55);
    ctx.closePath();
    ctx.fillStyle = o.foam;
    ctx.fill();
    ctx.lineWidth = o.line ?? 1.4;
    ctx.strokeStyle = o.ink;
    ctx.stroke();
    ctx.restore();
}

// The great wave in a box of w by h: it rises from the lower left corner and its crest hangs
// over the right half, fringed with fingers of foam.
// o: ink, indigo, blue, pale, foam.
function greatWave(ctx, w, h, o) {
    const per = 16;
    const back = points(scaled([[0, 1], [0.05, 0.72, 0.16, 0.44, 0.33, 0.24], [0.46, 0.09, 0.62, 0.01, 0.78, 0.04], [0.9, 0.065, 0.985, 0.15, 0.985, 0.29]], w, h), per);
    // The hollow side: the face of the wave up to the crest, then the underside of the crest.
    const face = points(scaled([[0.72, 1], [0.56, 0.84, 0.47, 0.64, 0.48, 0.47], [0.49, 0.33, 0.58, 0.235, 0.71, 0.2]], w, h), per * 1.5);
    const lip = points(scaled([[0.71, 0.2], [0.81, 0.175, 0.93, 0.2, 0.985, 0.29]], w, h), per);
    // Where the foam of the back gives way to the blue of the face.
    const edge = points(scaled([[0.1, 1], [0.12, 0.72, 0.21, 0.47, 0.36, 0.3], [0.46, 0.185, 0.55, 0.15, 0.62, 0.16], [0.65, 0.165, 0.68, 0.18, 0.71, 0.2]], w, h), per);
    const hollow = face.concat(lip.slice(1));
    const unit = w / 560;

    polygon(ctx, back, hollow);
    ctx.fillStyle = o.foam;
    ctx.fill();

    ctx.save();
    ctx.clip();
    polygon(ctx, edge, face);
    ctx.fillStyle = o.indigo;
    ctx.fill();
    const bands = [[0.16, 0.34, o.blue], [0.5, 0.62, o.blue], [0.78, 0.86, o.pale]];
    for (let i = 0; i < bands.length; i++) {
        polygon(ctx, between(edge, face, bands[i][0]), between(edge, face, bands[i][1]));
        ctx.fillStyle = bands[i][2];
        ctx.fill();
    }

    // The foam froths over the blue, and throws drops ahead of it.
    ctx.fillStyle = o.foam;
    for (let i = 2; i < edge.length - 1; i++) {
        if (noise(i + 7) < 0.25)
            continue;
        ctx.beginPath();
        ctx.arc(edge[i][0] + (noise(i + 40) - 0.2) * 9 * unit, edge[i][1] + (noise(i + 80) - 0.2) * 9 * unit, (3 + 11 * noise(i) * noise(i + 3)) * unit, 0, 2 * Math.PI);
        ctx.fill();
    }
    const drops = between(edge, face, 0.3);
    for (let i = 3; i < drops.length - 2; i++) {
        for (let k = 0; k < 2; k++) {
            ctx.beginPath();
            ctx.arc(drops[i][0] + (noise(i * 2 + k) - 0.5) * 34 * unit, drops[i][1] + (noise(i * 2 + k + 200) - 0.5) * 34 * unit, (1.2 + 2.4 * noise(i + k + 400)) * unit, 0, 2 * Math.PI);
            ctx.fill();
        }
    }

    // The back of the wave is shaded with long strokes of pale blue.
    const shade = between(back, edge, 0.5);
    ctx.strokeStyle = o.pale;
    ctx.lineCap = "round";
    for (let from = 4; from < shade.length - 16; from += 11) {
        ctx.lineWidth = (2.5 + 3 * noise(from)) * unit;
        ctx.beginPath();
        ctx.moveTo(shade[from][0], shade[from][1]);
        for (let i = from + 1; i <= from + 7; i++)
            ctx.lineTo(shade[i][0], shade[i][1]);
        ctx.stroke();
    }
    ctx.restore();

    // Fingers of foam run down the edge of the blue.
    for (let i = edge.length - 4; i > 5; i -= 3) {
        const tx = edge[i - 1][0] - edge[i + 1][0];
        const ty = edge[i - 1][1] - edge[i + 1][1];
        claw(ctx, edge[i][0], edge[i][1], Math.atan2(ty, tx) - 0.75 - 0.4 * noise(i + 5), (15 + 16 * noise(i + 60)) * unit, o);
    }

    polygon(ctx, back, hollow);
    ctx.lineWidth = 2.2;
    ctx.lineJoin = "round";
    ctx.strokeStyle = o.ink;
    ctx.stroke();

    // Longer ones hang from the crest, the longest at its tip.
    for (let i = 3; i < lip.length - 2; i += 4) {
        const tx = lip[i + 1][0] - lip[i - 1][0];
        const ty = lip[i + 1][1] - lip[i - 1][1];
        const reach = i / lip.length;
        claw(ctx, lip[i][0], lip[i][1], Math.atan2(ty, tx) + 0.9 + 0.7 * noise(i + 9), (26 + 26 * reach + 14 * noise(i)) * unit, o);
    }
    const tip = lip[lip.length - 1];
    const fan = [[0.75, 46], [1.2, 62], [1.65, 50], [2.15, 36]];
    for (let k = 0; k < fan.length; k++)
        claw(ctx, tip[0] - (3 + 9 * k) * unit, tip[1] - (6 - k) * unit, fan[k][0], fan[k][1] * unit, o);
}

function crests(ctx, w, h, o, dx, dy) {
    const p = o.period;
    const a = o.rise;
    const top = o.top + dy;
    const low = top + a;
    ctx.beginPath();
    let x = o.lead - p + dx;
    ctx.moveTo(x, h + dy + 4);
    ctx.lineTo(x, low);
    for (; x < w + p; x += p) {
        ctx.bezierCurveTo(x + 0.3 * p, low, x + 0.5 * p, top + 0.1 * a, x + 0.72 * p, top);
        ctx.bezierCurveTo(x + 0.86 * p, top - 0.02 * a, x + 0.97 * p, top + 0.22 * a, x + 0.93 * p, top + 0.52 * a);
        ctx.bezierCurveTo(x + 0.9 * p, top + 0.3 * a, x + 0.82 * p, top + 0.38 * a, x + 0.8 * p, top + 0.62 * a);
        ctx.bezierCurveTo(x + 0.8 * p, low - 0.08 * a, x + 0.9 * p, low, x + p, low);
    }
    ctx.lineTo(x, h + dy + 4);
    ctx.closePath();
}

// A swell across a band of w by h: crests of `rise` every `period`, each curling to the right,
// filled with `fills` laid one under the other, `step` apart.
// o: period, rise, top, lead, fills, step, ink, foam.
function swell(ctx, w, h, o) {
    crests(ctx, w, h, o, 0, 0);
    ctx.fillStyle = o.fills[0];
    ctx.fill();
    ctx.save();
    ctx.clip();
    for (let i = 1; i < o.fills.length; i++) {
        crests(ctx, w, h, o, -o.step[0] * i, o.step[1] * i);
        ctx.fillStyle = o.fills[i];
        ctx.fill();
    }
    ctx.restore();
    crests(ctx, w, h, o, 0, 0);
    ctx.lineWidth = o.line ?? 2;
    ctx.lineJoin = "round";
    ctx.strokeStyle = o.ink;
    ctx.stroke();
    if (!o.claws)
        return;
    for (let x = o.lead - o.period; x < w + o.period; x += o.period) {
        for (let k = 0; k < 3; k++)
            claw(ctx, x + 0.92 * o.period, o.top + 0.46 * o.rise, 0.9 + 0.55 * k, o.rise * (0.42 - 0.07 * k), o);
    }
}

// Drops of spray scattered in a box of w by h, thicker towards its left side.
function spray(ctx, w, h, count, color) {
    ctx.fillStyle = color;
    for (let i = 0; i < count; i++) {
        const along = noise(i) * noise(i + 500);
        ctx.beginPath();
        ctx.arc(along * w, noise(i + 1000) * h, 1.2 + 2.6 * noise(i + 1500), 0, 2 * Math.PI);
        ctx.fill();
    }
}

// The mountain, its foot centred on cx at `base`: a blue cone under a cap of snow.
// o: ink, indigo, foam.
function fuji(ctx, cx, base, w, h, o) {
    const outline = () => {
        ctx.beginPath();
        ctx.moveTo(cx - w / 2, base);
        ctx.bezierCurveTo(cx - w * 0.3, base - h * 0.2, cx - w * 0.14, base - h * 0.7, cx - w * 0.07, base - h);
        ctx.lineTo(cx + w * 0.07, base - h);
        ctx.bezierCurveTo(cx + w * 0.14, base - h * 0.7, cx + w * 0.3, base - h * 0.2, cx + w / 2, base);
        ctx.closePath();
    };
    outline();
    ctx.fillStyle = o.indigo;
    ctx.fill();
    ctx.save();
    ctx.clip();
    ctx.beginPath();
    ctx.moveTo(cx - w / 2, base - h * 1.1);
    ctx.lineTo(cx - w / 2, base - h * 0.5);
    const teeth = 7;
    for (let i = 1; i <= teeth; i++)
        ctx.lineTo(cx - w / 2 + (w * i) / teeth, base - h * (i % 2 === 0 ? 0.52 : 0.34));
    ctx.lineTo(cx + w / 2, base - h * 1.1);
    ctx.closePath();
    ctx.fillStyle = o.foam;
    ctx.fill();
    ctx.restore();
    outline();
    ctx.lineWidth = o.line ?? 1.4;
    ctx.lineJoin = "round";
    ctx.strokeStyle = o.ink;
    ctx.stroke();
}
