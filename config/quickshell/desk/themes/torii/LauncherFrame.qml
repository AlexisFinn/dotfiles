import QtQuick
import "Torii.js" as Torii

// The scene about the edges of the screen behind the launcher: a cherry tree up each side, its
// limbs in blossom reaching in, with a paler tree further back, a snowy ground that piles up a little
// at their feet, and a cornice hanging from the top edge with icicles under it. Flakes fall in
// between.
// It all fades in as `shown` goes from 0 to 1.
Item {
    id: frame

    opacity: shown

    // How far the launcher has come out: 0 below the screen, 1 in place.
    property real shown: 0

    readonly property int groundDepth: 90
    readonly property int sideDepth: 460
    readonly property int corniceDepth: 70

    // An uneven factor about 1 along an edge, at `s` from its start.
    function wave(s, seed, length) {
        return 0.62 + 0.26 * Math.sin(s / length + seed) + 0.12 * Math.sin(s / (length * 0.35) + seed * 2.3);
    }

    // Snow lying along an edge that runs on the x axis from 0 to `length`, `thickness(x)` deep
    // towards positive y, with its shade along the inner rim.
    function rim(ctx, length, thickness) {
        ctx.beginPath();
        ctx.moveTo(-2, -2);
        for (let x = -2; x <= length + 2; x += 2)
            ctx.lineTo(x, thickness(x));
        ctx.lineTo(length + 2, -2);
        ctx.closePath();
        ctx.fillStyle = Theme.snow;
        ctx.fill();

        ctx.beginPath();
        ctx.moveTo(0, thickness(0) - 1.2);
        for (let x = 0; x <= length; x += 3)
            ctx.lineTo(x, thickness(x) - 1.2);
        ctx.lineWidth = 1.2;
        ctx.strokeStyle = Theme.snowShade;
        ctx.stroke();
    }

    // How deep the snow lies on the ground at `x`: a little deeper at the feet of the trunks.
    function groundSnow(x) {
        const bank = s => 22 * Math.exp(-s / 90);
        return 18 * wave(x, 1, 26) + bank(x) + bank(width - x);
    }

    function corniceSnow(x) {
        return 4 + 9 * wave(x, 5, 21) + 6 * Math.max(0, Math.sin(x / 57 + 1.3)) ** 3;
    }

    // A band along the quadratic curve from `a` through the control `c` to `b`, `across(t)` wide
    // and pushed `lift(t)` towards its upper side, at `t` from 0 at `a` to 1 at `b`.
    function band(ctx, a, c, b, across, lift, fill) {
        const upper = [];
        const lower = [];
        for (let step = 0; step <= 12; step++) {
            const t = step / 12;
            const u = 1 - t;
            const x = u * u * a[0] + 2 * u * t * c[0] + t * t * b[0];
            const y = u * u * a[1] + 2 * u * t * c[1] + t * t * b[1];
            const dx = 2 * u * (c[0] - a[0]) + 2 * t * (b[0] - c[0]);
            const dy = 2 * u * (c[1] - a[1]) + 2 * t * (b[1] - c[1]);
            const norm = Math.hypot(dx, dy) || 1;
            // The normal that points up the screen.
            let nx = dy / norm;
            let ny = -dx / norm;
            if (ny > 0) {
                nx = -nx;
                ny = -ny;
            }
            const half = across(t) / 2;
            const cx = x + nx * lift(t);
            const cy = y + ny * lift(t);
            upper.push([cx + nx * half, cy + ny * half]);
            lower.push([cx - nx * half, cy - ny * half]);
        }
        ctx.beginPath();
        ctx.moveTo(upper[0][0], upper[0][1]);
        for (const point of upper.slice(1))
            ctx.lineTo(point[0], point[1]);
        for (const point of lower.reverse())
            ctx.lineTo(point[0], point[1]);
        ctx.closePath();
        ctx.fillStyle = fill;
        ctx.fill();
    }

    // A limb from (x, y) heading at `angle` (0 to the right, positive downwards), `length` long
    // and `thick` wide at its root, that bends a little, sags as it thins and forks `depth` times
    // more. Its upper side catches the light and, where it lies flat enough, snow; the last twigs
    // end in blossom. `p`: { bark, light, snow, tones }, `tones` null for a bare tree.
    function limb(ctx, x, y, angle, length, thick, depth, seed, p) {
        const bend = (Torii.noise(seed) - 0.5) * 0.6 + 0.08;
        const c = [x + Math.cos(angle) * length * 0.5, y + Math.sin(angle) * length * 0.5];
        const end = angle + bend;
        const b = [c[0] + Math.cos(end) * length * 0.5, c[1] + Math.sin(end) * length * 0.5];
        const tip = thick * 0.62;
        const width = t => thick + (tip - thick) * t;
        band(ctx, [x, y], c, b, width, () => 0, p.bark);
        band(ctx, [x, y], c, b, t => width(t) * 0.3, t => width(t) * 0.22, p.light);

        const flat = Math.max(0, 1 - Math.abs(Math.sin(angle)) * 1.6);
        if (p.snow && thick > 3 && flat > 0) {
            const deep = Math.min(5, thick * 0.5) * flat;
            const lie = t => deep * Math.sqrt(Math.max(0, Math.sin(Math.PI * t))) * (0.7 + 0.3 * Math.sin(t * 9 + seed));
            band(ctx, [x, y], c, b, lie, t => width(t) / 2 + lie(t) / 2 - 0.8, p.snow);
        }

        if (depth === 0) {
            if (p.tones)
                Torii.cluster(ctx, b[0], b[1], 6 + 6 * Torii.noise(seed + 1), seed, p.tones);
            return;
        }
        const spread = 0.35 + 0.35 * Torii.noise(seed + 2);
        const shorter = 0.64 + 0.14 * Torii.noise(seed + 3);
        limb(ctx, b[0], b[1], end - spread, length * shorter, tip * 0.82, depth - 1, seed * 1.7 + 1, p);
        limb(ctx, b[0], b[1], end + spread * 0.7 + 0.12, length * shorter * 0.85, tip * 0.7, depth - 1, seed * 2.3 + 5, p);
        // A twig from the middle of the longer limbs.
        if (depth >= 2) {
            const u = 0.5;
            const mx = (1 - u) * (1 - u) * x + 2 * u * (1 - u) * c[0] + u * u * b[0];
            const my = (1 - u) * (1 - u) * y + 2 * u * (1 - u) * c[1] + u * u * b[1];
            limb(ctx, mx, my, angle - 0.9 - 0.3 * Torii.noise(seed + 4), length * 0.38, thick * 0.35, 0, seed * 3.1 + 2, p);
        }
    }

    // A cherry trunk standing up the left of a canvas `height` tall, its far side off the screen:
    // it narrows and sways as it rises, flares into roots at its foot, and wears the pale
    // horizontal marks of cherry bark, a few knots and a broken stub. `forks` gives the heights,
    // as fractions of `height` from the top, of the limbs it puts out towards the right. A paler
    // tree stands further back.
    function trunk(ctx, height, seed, forks) {
        // The canvas is painted once before it is laid out.
        if (height <= 0)
            return;
        const tones = Theme.blossom;
        const sway = s => 14 * Math.sin(s / 300 + seed) + 6 * Math.sin(s / 110 + seed * 1.7);
        const edge = y => {
            const s = height - y;
            return 62 + 34 * Math.max(0, 1 - s / height) + sway(s) + 3 * wave(s, seed, 17) + 46 * Math.exp(-s / 45);
        };

        // The tree further back, in the mist.
        const far = {
            bark: Theme.faded(Theme.iceShade, 0.5),
            light: Theme.faded(Theme.iceDeep, 0.35),
            snow: Theme.faded(Theme.snow, 0.4),
            tones: null
        };
        const behind = 190 + 40 * Torii.noise(seed + 9);
        band(ctx, [behind, height + 4], [behind - 20, height * 0.5], [behind + 8, -4], t => 22 - 10 * t, () => 0, far.bark);
        limb(ctx, behind - 8, height * 0.42, -0.5, 70, 8, 2, seed + 11, far);
        limb(ctx, behind - 14, height * 0.62, Math.PI + 0.4, 50, 7, 1, seed + 13, far);

        // The roots, which the snow of the ground buries.
        band(ctx, [edge(height - 40) - 20, height - 40], [edge(height - 20) + 20, height - 14], [edge(height) + 60, height + 6], t => 26 - 18 * t, () => 0, Theme.timber);
        band(ctx, [edge(height - 30) - 30, height - 30], [edge(height - 10) - 10, height - 4], [edge(height) + 10, height + 10], t => 20 - 12 * t, () => 0, Theme.timberDeep);

        ctx.beginPath();
        ctx.moveTo(-2, -2);
        for (let y = -2; y <= height + 2; y += 3)
            ctx.lineTo(edge(y), y);
        ctx.lineTo(-2, height + 2);
        ctx.closePath();
        // Round in the light from the inside of the screen, its far side in shadow.
        const body = ctx.createLinearGradient(0, 0, edge(height / 2), 0);
        body.addColorStop(0, Theme.timberDeep);
        body.addColorStop(0.6, Theme.timber);
        body.addColorStop(0.92, Theme.timberLight);
        body.addColorStop(1, Theme.timber);
        ctx.fillStyle = body;
        ctx.fill();

        // A few long fissures in the bark.
        for (let index = 0; index < 4; index++) {
            const across = 0.3 + 0.5 * Torii.noise(seed + index * 1.31);
            const top = height * Torii.noise(seed + index * 2.7) * 0.7;
            const long = 120 + 260 * Torii.noise(seed + index * 3.3);
            ctx.beginPath();
            for (let y = top; y < Math.min(height, top + long); y += 5)
                ctx.lineTo(edge(y) * across + 2.5 * Math.sin(y / 31 + index), y);
            ctx.lineWidth = 1.4;
            ctx.strokeStyle = Theme.faded(Theme.timberDeep, 0.8);
            ctx.stroke();
        }

        // The marks of cherry bark: short pale dashes across the trunk, bowed by its roundness.
        for (let index = 0; index < 140; index++) {
            const y = height * Torii.noise(seed * 3 + index * 0.731);
            const reach = edge(y);
            const x = reach * (0.18 + 0.74 * Torii.noise(seed + index * 1.913));
            const long = 5 + 11 * Torii.noise(index * 2.17 + seed);
            const lit = x / reach;
            Torii.dab(ctx, x, y, long, 1.2 + 1.1 * Torii.noise(index * 4.3), (lit - 0.5) * 0.18, Theme.faded(Theme.bark, 0.12 + 0.35 * lit));
        }

        // Knots, dark in a paler ring.
        for (let index = 0; index < 3; index++) {
            const y = height * (0.15 + 0.7 * Torii.noise(seed + index * 7.7));
            const x = edge(y) * (0.45 + 0.35 * Torii.noise(seed + index * 8.1));
            Torii.dab(ctx, x, y, 16, 8, 0.1, Theme.faded(Theme.timberLight, 0.8));
            Torii.dab(ctx, x + 1, y + 0.5, 10, 4.5, 0.1, Theme.timberDeep);
        }

        // A pale rim of light along the inner edge sets the trunk off the dark backdrop.
        ctx.beginPath();
        for (let y = -2; y <= height + 2; y += 3)
            ctx.lineTo(edge(y) - 1, y);
        ctx.lineWidth = 2;
        ctx.strokeStyle = Theme.faded(Theme.bark, 0.75);
        ctx.stroke();

        const near = {
            bark: Theme.timber,
            light: Theme.timberLight,
            snow: Theme.snow,
            tones
        };

        // A broken stub, its cut face pale, with snow on it.
        const stubY = height * (0.2 + 0.1 * Torii.noise(seed + 5));
        const stubX = edge(stubY) - 8;
        band(ctx, [stubX, stubY], [stubX + 14, stubY - 3], [stubX + 26, stubY - 8], t => 16 - 5 * t, () => 0, Theme.timber);
        Torii.dab(ctx, stubX + 26, stubY - 8, 6, 5.5, -0.3, Theme.timberLight);
        Torii.dab(ctx, stubX + 13, stubY - 11, 14, 3, -0.25, Theme.snow);

        forks.forEach((fork, number) => {
            const y = height * fork;
            const x = edge(y) - 10;
            // The wood of the trunk swells about the root of the limb.
            Torii.dab(ctx, x + 2, y + 9, 26, 12, -0.4, Theme.timber);
            limb(ctx, x, y, -0.3 - 0.3 * Torii.noise(seed + number), 95 + 25 * Torii.noise(seed + number * 2.2), 22, 4, seed + number * 17 + 3, near);
        });

        // Petals shed down the side of the trunk.
        for (let index = 0; index < 10; index++) {
            const y = height * (0.2 + 0.7 * Torii.noise(seed + index * 3.9));
            const x = edge(y) + 20 + 160 * Torii.noise(seed + index * 5.7);
            Torii.dab(ctx, x, y, 5, 2.4, Torii.noise(index + seed) * 3, index % 3 ? tones.mid : tones.pale);
        }
    }

    Connections {
        target: Theme
        function onPaletteChanged() {
            ground.requestPaint();
            left.requestPaint();
            right.requestPaint();
            cornice.requestPaint();
        }
    }

    // The flakes fall behind the trunks and the ground.
    Item {
        id: flakes
        anchors.fill: parent
        visible: frame.shown > 0

        Repeater {
            model: 48

            Rectangle {
                required property int index
                readonly property real seed: index * 7.13 + 3
                readonly property real size: 2 + 3.5 * Torii.noise(seed)
                property real fall: 0

                width: size
                height: size
                radius: size / 2
                color: Theme.snow
                opacity: 0.45 + 0.45 * Torii.noise(seed + 1)
                x: flakes.width * Torii.noise(seed + 2) + 16 * Math.sin(fall * Math.PI * (2 + 4 * Torii.noise(seed + 3)) + seed)
                y: ((fall + Torii.noise(seed + 4)) % 1) * (flakes.height + 20) - 10

                // The bigger flakes, nearer, fall faster.
                NumberAnimation on fall {
                    from: 0
                    to: 1
                    duration: 16000 - 1800 * size
                    loops: Animation.Infinite
                    running: flakes.visible
                }
            }
        }
    }

    Canvas {
        id: left
        width: frame.sideDepth
        height: parent.height

        onHeightChanged: requestPaint()

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            frame.trunk(ctx, height, 2, [0.34, 0.7]);
        }
    }

    // The right trunk is the left one seen in a mirror, with boughs of its own.
    Canvas {
        id: right
        x: parent.width - width
        width: frame.sideDepth
        height: parent.height

        onHeightChanged: requestPaint()

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            ctx.translate(width, 0);
            ctx.scale(-1, 1);
            frame.trunk(ctx, height, 7, [0.5]);
        }
    }

    // The cornice hangs over the tops of the trunks.
    Canvas {
        id: cornice
        width: parent.width
        height: frame.corniceDepth

        onWidthChanged: requestPaint()

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            // Icicles first, so that the snow covers their roots.
            for (let x = 30 + 80 * Torii.noise(2), index = 0; x < width - 20; x += 45 + 110 * Torii.noise(index * 1.7 + 3), index++) {
                const root = frame.corniceSnow(x) - 2;
                const long = 8 + 34 * Torii.noise(index * 2.9 + 1) ** 2;
                const wide = 2.5 + 3 * Torii.noise(index * 4.1 + 6);
                ctx.beginPath();
                ctx.moveTo(x - wide, root);
                ctx.quadraticCurveTo(x - wide * 0.3, root + long * 0.6, x, root + long);
                ctx.quadraticCurveTo(x + wide * 0.4, root + long * 0.5, x + wide, root);
                ctx.closePath();
                ctx.fillStyle = Theme.faded(Theme.ice, 0.85);
                ctx.fill();
                ctx.beginPath();
                ctx.moveTo(x - wide * 0.45, root + 1);
                ctx.lineTo(x - wide * 0.1, root + long * 0.7);
                ctx.lineWidth = 1;
                ctx.strokeStyle = Theme.faded(Theme.snow, 0.8);
                ctx.stroke();
            }
            frame.rim(ctx, width, frame.corniceSnow);
        }
    }

    // The ground covers the feet of the trunks.
    Canvas {
        id: ground
        y: parent.height - height
        width: parent.width
        height: frame.groundDepth

        onWidthChanged: requestPaint()

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            ctx.save();
            ctx.translate(0, height);
            ctx.scale(1, -1);
            frame.rim(ctx, width, frame.groundSnow);
            ctx.restore();

            // Petals blown onto the snow.
            const tones = Theme.blossom;
            for (let index = 0; index < 26; index++) {
                const x = width * Torii.noise(index * 3.1 + 8);
                const y = height - frame.groundSnow(x) + 4 + 8 * Torii.noise(index + 2);
                Torii.dab(ctx, x, y, 5.4, 2.6, Torii.noise(index + 4) * 3, index % 3 ? tones.mid : tones.deep);
            }
        }
    }
}
