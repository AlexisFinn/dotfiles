.pragma library

// Drawing of the botanical motif on a canvas context: two hairline stems twining in opposite
// phase along a path, a slender leaf at each crest pointing the way the vine runs.
//
// A path is an object `{ length, at(s) }`, `at` giving the point at the distance `s` from its
// start and the unit tangent there: `{ x, y, tx, ty }`. Offsets across a path are positive on the
// left of the direction of travel, which is the outside of a path running clockwise.

function linePath(x0, y0, x1, y1) {
    const dx = x1 - x0, dy = y1 - y0;
    const length = Math.hypot(dx, dy);
    return {
        length,
        at: s => ({ x: x0 + dx * s / length, y: y0 + dy * s / length, tx: dx / length, ty: dy / length })
    };
}

// An arc running clockwise on screen from the angle `start`, in radians.
function arcPath(cx, cy, radius, start, sweep) {
    return {
        length: radius * sweep,
        at: s => {
            const angle = start + s / radius;
            return {
                x: cx + radius * Math.cos(angle),
                y: cy + radius * Math.sin(angle),
                tx: -Math.sin(angle),
                ty: Math.cos(angle)
            };
        }
    };
}

// The outline of a rounded rectangle, clockwise from the left end of its top side.
function roundedRectPath(x, y, width, height, radius) {
    const quarter = Math.PI / 2;
    const right = x + width, bottom = y + height;
    const parts = [
        linePath(x + radius, y, right - radius, y),
        arcPath(right - radius, y + radius, radius, -quarter, quarter),
        linePath(right, y + radius, right, bottom - radius),
        arcPath(right - radius, bottom - radius, radius, 0, quarter),
        linePath(right - radius, bottom, x + radius, bottom),
        arcPath(x + radius, bottom - radius, radius, quarter, quarter),
        linePath(x, bottom - radius, x, y + radius),
        arcPath(x + radius, y + radius, radius, 2 * quarter, quarter)
    ];
    const length = parts.reduce((sum, part) => sum + part.length, 0);
    return {
        length,
        at: s => {
            let rest = ((s % length) + length) % length;
            for (const part of parts) {
                if (rest <= part.length)
                    return part.at(rest);
                rest -= part.length;
            }
            return parts[0].at(0);
        }
    };
}

// The point at the distance `s` along the path, moved `offset` across it.
function offsetPoint(path, s, offset) {
    const p = path.at(s);
    return { x: p.x + p.ty * offset, y: p.y - p.tx * offset, tx: p.tx, ty: p.ty };
}

// A slender leaf from its base along `angle`: two halves of different tone on either side of a
// pale midrib, outlined in ink. `bend` curves it, towards its left when negative.
function leaf(ctx, x, y, angle, length, width, bend, light, dark, rib) {
    const half = side => {
        ctx.beginPath();
        ctx.moveTo(0, 0);
        ctx.quadraticCurveTo(length * 0.42, 2 * bend + side * 2.1 * width, length, 0);
        ctx.quadraticCurveTo(length * 0.5, 2 * bend, 0, 0);
        ctx.closePath();
        ctx.fill();
    };
    ctx.save();
    ctx.translate(x, y);
    ctx.rotate(angle);
    ctx.beginPath();
    ctx.moveTo(0, 0);
    ctx.quadraticCurveTo(length * 0.42, 2 * bend - 2.1 * width, length, 0);
    ctx.quadraticCurveTo(length * 0.42, 2 * bend + 2.1 * width, 0, 0);
    ctx.closePath();
    ctx.lineJoin = "round";
    ctx.lineWidth = 1.5;
    ctx.strokeStyle = Qt.rgba(0, 0, 0, 0.45);
    ctx.stroke();
    ctx.fillStyle = light;
    half(-1);
    ctx.fillStyle = dark;
    half(1);
    ctx.beginPath();
    ctx.moveTo(0, 0);
    ctx.quadraticCurveTo(length * 0.5, 2 * bend, length * 0.85, bend * 0.25);
    ctx.lineWidth = 0.6;
    ctx.strokeStyle = rib;
    ctx.stroke();
    ctx.restore();
}

// A cherry blossom of five petals around a darker heart, outlined in ink. The petals are notched
// and veined from a radius of 8.
function blossom(ctx, x, y, radius, petal, deep, heart, rotation, ink) {
    const r = radius;
    const detailed = r >= 8;
    const outline = () => {
        ctx.beginPath();
        ctx.moveTo(0, 0);
        if (detailed) {
            ctx.bezierCurveTo(-0.66 * r, -0.3 * r, -0.52 * r, -1.03 * r, -0.1 * r, -0.96 * r);
            ctx.lineTo(0, -0.8 * r);
            ctx.lineTo(0.1 * r, -0.96 * r);
            ctx.bezierCurveTo(0.52 * r, -1.03 * r, 0.66 * r, -0.3 * r, 0, 0);
        } else {
            ctx.bezierCurveTo(-0.66 * r, -0.4 * r, -0.5 * r, -1.2 * r, 0, -r);
            ctx.bezierCurveTo(0.5 * r, -1.2 * r, 0.66 * r, -0.4 * r, 0, 0);
        }
        ctx.closePath();
    };
    const petals = paint => {
        for (let i = 0; i < 5; i++) {
            ctx.save();
            ctx.rotate(i * 2 * Math.PI / 5);
            paint();
            ctx.restore();
        }
    };
    ctx.save();
    ctx.translate(x, y);
    ctx.rotate(rotation || 0);
    ctx.lineJoin = "round";
    ctx.lineWidth = detailed ? 2 : 1.6;
    ctx.strokeStyle = ink || Qt.rgba(0, 0, 0, 0.5);
    petals(() => {
        outline();
        ctx.stroke();
    });
    ctx.fillStyle = petal;
    petals(() => {
        outline();
        ctx.fill();
    });
    if (detailed) {
        ctx.lineWidth = 0.7;
        ctx.strokeStyle = deep;
        petals(() => {
            ctx.beginPath();
            ctx.moveTo(0, -0.2 * r);
            ctx.lineTo(0, -0.62 * r);
            ctx.stroke();
        });
        ctx.fillStyle = heart;
        for (let i = 0; i < 5; i++) {
            const a = (i + 0.5) * 2 * Math.PI / 5 - Math.PI / 2;
            ctx.beginPath();
            ctx.arc(0.42 * r * Math.cos(a), 0.42 * r * Math.sin(a), 0.07 * r, 0, 2 * Math.PI);
            ctx.fill();
        }
    }
    ctx.beginPath();
    ctx.arc(0, 0, 0.26 * r, 0, 2 * Math.PI);
    ctx.fillStyle = deep;
    ctx.fill();
    ctx.beginPath();
    ctx.arc(0, 0, Math.max(0.6, 0.11 * r), 0, 2 * Math.PI);
    ctx.fillStyle = heart;
    ctx.fill();
    ctx.restore();
}

// A closed bud: a small round dot over its shadow.
function bud(ctx, x, y, radius, color) {
    ctx.beginPath();
    ctx.arc(x + 0.5, y + 0.9, radius + 0.4, 0, 2 * Math.PI);
    ctx.fillStyle = Qt.rgba(0, 0, 0, 0.25);
    ctx.fill();
    ctx.beginPath();
    ctx.arc(x, y, radius, 0, 2 * Math.PI);
    ctx.fillStyle = color;
    ctx.fill();
}

// The vine along a path, between the distances `from` and `to` when given. `o` holds its
// measures (wave, amplitude, leafLength, leafWidth, optional weight) and its tones (pale and mid
// for the stems, light and dark for the leaves).
function vine(ctx, path, o) {
    const from = o.from === undefined ? 0 : o.from;
    const to = Math.min(o.to === undefined ? path.length : o.to, path.length);
    if (to - from < 1)
        return;
    const weight = o.weight || 1;
    const swing = s => o.amplitude * Math.sin(2 * Math.PI * s / o.wave);
    const stem = (side, dx, dy) => {
        ctx.beginPath();
        for (let s = from; ; s += 1.5) {
            const at = Math.min(s, to);
            const p = offsetPoint(path, at, side * swing(at));
            if (s === from)
                ctx.moveTo(p.x + dx, p.y + dy);
            else
                ctx.lineTo(p.x + dx, p.y + dy);
            if (at >= to)
                break;
        }
        ctx.stroke();
    };
    ctx.lineCap = "round";
    ctx.lineJoin = "round";
    ctx.strokeStyle = Qt.rgba(0, 0, 0, 0.4);
    ctx.lineWidth = 1.3 * weight + 1.6;
    stem(1, 0, 0.4);
    stem(-1, 0, 0.4);
    ctx.strokeStyle = o.mid;
    ctx.lineWidth = 0.9 * weight;
    stem(-1, 0, 0);
    ctx.strokeStyle = o.pale;
    ctx.lineWidth = 1.3 * weight;
    stem(1, 0, 0);

    const tilt = 15 * Math.PI / 180;
    for (let index = 0; ; index++) {
        const s = o.wave / 4 + index * o.wave / 2;
        if (s > to - 1)
            break;
        if (s < from)
            continue;
        const outward = index % 2 === 0;
        const p = offsetPoint(path, s, outward ? o.amplitude : -o.amplitude);
        const angle = Math.atan2(p.ty, p.tx) + (outward ? -tilt : tilt);
        leaf(ctx, p.x, p.y, angle, o.leafLength * (outward ? 1 : 0.85), o.leafWidth, outward ? -0.9 : 0.9,
             outward ? o.light : o.dark, outward ? o.dark : o.deep || o.dark, o.pale);
    }
}

// The wave nearest to `wanted` that fits a whole number of times in `length`.
function fittedWave(length, wanted) {
    return length / Math.max(1, Math.round(length / wanted));
}

// The stretch of a closed path that starts at the distance `start`, negative to start before
// the origin of the path, and runs for `length`.
function stretch(path, start, length) {
    return { length, at: s => path.at(start + s) };
}

// A bellflower hanging from an arched stalk that bears one leaf, centred on a box 22 wide and
// 24 tall. `fill` and `line` colour the bell, `vein` its ribs and `heart` its pistil.
function bellflower(ctx, x, y, fill, line, vein, heart, stalk, light, dark) {
    const cx = x + 3.5, top = y - 6.5;
    ctx.lineCap = "round";
    ctx.lineJoin = "round";
    const arch = () => {
        ctx.beginPath();
        ctx.moveTo(x - 5, y + 10.5);
        ctx.bezierCurveTo(x - 7.5, y - 1, x - 3.5, y - 12.5, cx, top);
        ctx.stroke();
    };
    ctx.strokeStyle = Qt.rgba(0, 0, 0, 0.4);
    ctx.lineWidth = 2.6;
    arch();
    ctx.strokeStyle = stalk;
    ctx.lineWidth = 1.2;
    arch();
    leaf(ctx, x - 5.6, y + 4.5, -2.25, 8, 1.6, 0.6, light, dark, stalk);

    ctx.beginPath();
    ctx.moveTo(cx, top + 12.6);
    ctx.lineTo(cx, top + 14.6);
    ctx.lineWidth = 0.9;
    ctx.strokeStyle = heart;
    ctx.stroke();
    ctx.beginPath();
    ctx.arc(cx, top + 15, 1.1, 0, 2 * Math.PI);
    ctx.fillStyle = heart;
    ctx.fill();

    ctx.beginPath();
    ctx.moveTo(cx, top);
    ctx.bezierCurveTo(cx - 4.6, top + 0.4, cx - 2.6, top + 8, cx - 6, top + 11.6);
    ctx.quadraticCurveTo(cx - 2.6, top + 10.6, cx, top + 13.4);
    ctx.quadraticCurveTo(cx + 2.6, top + 10.6, cx + 6, top + 11.6);
    ctx.bezierCurveTo(cx + 2.6, top + 8, cx + 4.6, top + 0.4, cx, top);
    ctx.closePath();
    ctx.lineWidth = 2;
    ctx.strokeStyle = line;
    ctx.stroke();
    ctx.fillStyle = fill;
    ctx.fill();
    ctx.lineWidth = 0.7;
    ctx.strokeStyle = vein;
    for (const side of [-1, 1]) {
        ctx.beginPath();
        ctx.moveTo(cx + side * 0.6, top + 2.5);
        ctx.quadraticCurveTo(cx + side * 1.6, top + 7, cx + side * 3, top + 10.2);
        ctx.stroke();
    }
}

// The outline of a broad leaf standing on its base in the box (x, y, width, height): the base
// in the middle of the bottom side, the tip on the top side, a little off the middle.
function bladeOutline(ctx, x, y, width, height) {
    const X = u => x + u * width, Y = v => y + v * height;
    ctx.beginPath();
    ctx.moveTo(X(0.5), Y(1));
    ctx.bezierCurveTo(X(0.8), Y(1.02), X(1), Y(0.86), X(1), Y(0.62));
    ctx.bezierCurveTo(X(1), Y(0.34), X(0.66), Y(0.1), X(0.53), Y(0));
    ctx.bezierCurveTo(X(0.36), Y(0.1), X(0), Y(0.34), X(0), Y(0.62));
    ctx.bezierCurveTo(X(0), Y(0.86), X(0.2), Y(1.02), X(0.5), Y(1));
    ctx.closePath();
}

// A broad leaf in that box, over its shadow: two tones on either side of its midrib, veins
// that curve up from the midrib to the margin, and a rim. `o`: { fill, light, rim, vein, veins }.
function blade(ctx, x, y, width, height, o) {
    const X = u => x + u * width, Y = v => y + v * height;
    // The midrib runs from the base to the tip; `rib(t)` is the point at `t` along it.
    const rib = t => {
        const r = 1 - t;
        return [r * r * r * 0.5 + 3 * r * r * t * 0.5 + 3 * r * t * t * 0.47 + t * t * t * 0.53, r * r * r + 3 * r * r * t * 0.6 + 3 * r * t * t * 0.3];
    };
    const midrib = () => {
        ctx.moveTo(X(0.5), Y(1));
        ctx.bezierCurveTo(X(0.5), Y(0.6), X(0.47), Y(0.3), X(0.53), Y(0));
    };

    ctx.save();
    ctx.translate(3, 6);
    bladeOutline(ctx, x, y, width, height);
    ctx.fillStyle = Qt.rgba(0, 0, 0, 0.35);
    ctx.fill();
    ctx.restore();

    bladeOutline(ctx, x, y, width, height);
    ctx.fillStyle = o.fill;
    ctx.fill();

    ctx.save();
    bladeOutline(ctx, x, y, width, height);
    ctx.clip();
    ctx.beginPath();
    midrib();
    ctx.lineTo(X(1), Y(0));
    ctx.lineTo(X(1), Y(1.03));
    ctx.closePath();
    ctx.fillStyle = o.light;
    ctx.fill();

    ctx.lineCap = "round";
    ctx.strokeStyle = o.vein;
    ctx.lineWidth = Math.max(1, width / 420);
    for (let index = 0; index < o.veins; index++) {
        const [u, v] = rib(0.12 + 0.74 * index / Math.max(1, o.veins - 1));
        for (let side = -1; side <= 1; side += 2) {
            ctx.beginPath();
            ctx.moveTo(X(u), Y(v));
            ctx.quadraticCurveTo(X(u + side * 0.26), Y(v - 0.03), X(u + side * 0.5), Y(v - 0.2));
            ctx.stroke();
        }
    }
    ctx.beginPath();
    midrib();
    ctx.lineWidth = Math.max(1.5, width / 260);
    ctx.stroke();
    ctx.restore();

    bladeOutline(ctx, x, y, width, height);
    ctx.lineJoin = "round";
    ctx.lineWidth = 2;
    ctx.strokeStyle = o.rim;
    ctx.stroke();
}

// A wide open flower of five broad petals that overlap, each outlined in ink, a deep throat and
// a pale column of stamens leaning out of it. `o`: { petal, deep, throat, heart, ink }.
function hibiscus(ctx, x, y, radius, rotation, o) {
    const r = radius;
    const petal = () => {
        ctx.beginPath();
        ctx.moveTo(0, 0);
        ctx.bezierCurveTo(-0.8 * r, -0.3 * r, -0.72 * r, -1.08 * r, -0.04 * r, -r);
        ctx.bezierCurveTo(0.66 * r, -1.06 * r, 0.8 * r, -0.36 * r, 0, 0);
        ctx.closePath();
    };
    ctx.save();
    ctx.translate(x, y);
    ctx.rotate(rotation);
    ctx.lineJoin = "round";
    for (let index = 0; index < 5; index++) {
        ctx.save();
        ctx.rotate(index * 2 * Math.PI / 5);
        petal();
        ctx.fillStyle = o.petal;
        ctx.fill();
        // The side of each petal that lies under its neighbour is in shade.
        ctx.save();
        petal();
        ctx.clip();
        ctx.beginPath();
        ctx.ellipse(-1.5 * r, -1.25 * r, 1.25 * r, 1.5 * r);
        ctx.fillStyle = o.deep;
        ctx.fill();
        ctx.restore();
        petal();
        ctx.lineWidth = Math.max(1.2, r / 22);
        ctx.strokeStyle = o.ink;
        ctx.stroke();
        ctx.beginPath();
        ctx.moveTo(0, -0.3 * r);
        ctx.quadraticCurveTo(0.05 * r, -0.6 * r, -0.02 * r, -0.82 * r);
        ctx.lineWidth = Math.max(0.7, r / 40);
        ctx.strokeStyle = o.deep;
        ctx.stroke();
        ctx.restore();
    }
    const throat = ctx.createRadialGradient(0, 0, 0.06 * r, 0, 0, 0.5 * r);
    throat.addColorStop(0, o.throat);
    throat.addColorStop(1, Qt.rgba(o.throat.r, o.throat.g, o.throat.b, 0));
    ctx.beginPath();
    ctx.arc(0, 0, 0.5 * r, 0, 2 * Math.PI);
    ctx.fillStyle = throat;
    ctx.fill();

    ctx.beginPath();
    ctx.moveTo(0, 0);
    ctx.quadraticCurveTo(0.2 * r, -0.12 * r, 0.3 * r, -0.36 * r);
    ctx.lineCap = "round";
    ctx.lineWidth = Math.max(1.6, 0.085 * r);
    ctx.strokeStyle = o.heart;
    ctx.stroke();
    for (let index = 0; index < 4; index++) {
        ctx.beginPath();
        ctx.arc((0.2 + 0.05 * index) * r + (index % 2 ? 0.07 : -0.05) * r, (-0.2 - 0.07 * index) * r, Math.max(1, 0.05 * r), 0, 2 * Math.PI);
        ctx.fillStyle = o.heart;
        ctx.fill();
    }
    ctx.restore();
}
