import QtQuick
import "Rune.js" as Rune

// The glade about the edges of the screen behind the launcher: an old tree up each side, its
// roots in the meadow and its boughs lost in the canopy that hangs from the top edge, lesser
// stones in the grass, and fireflies adrift in between.
// It comes out of the dark as `shown` leaves 0, sooner than the launcher is in place.
Item {
    id: frame

    opacity: Math.min(1, shown * 2.5)

    // How far the launcher has come out: 0 below the ground, 1 in place.
    property real shown: 0

    readonly property int sideDepth: 520
    readonly property int canopyDepth: 290
    readonly property int groundDepth: 150

    // A creeper that hangs `long` down from (x, y), swaying a little, with a leaf on one side then
    // the other.
    function creeper(ctx, x, y, long, seed) {
        const sway = s => 5 * Math.sin(s / 34 + seed) * s / long;
        ctx.beginPath();
        ctx.moveTo(x, y);
        for (let s = 6; s <= long; s += 6)
            ctx.lineTo(x + sway(s), y + s);
        ctx.lineCap = "round";
        ctx.lineWidth = 1.3;
        ctx.strokeStyle = Theme.mossDeep;
        ctx.stroke();
        for (let s = 10, index = 0; s < long; s += 11 + 6 * Rune.noise(seed + index), index++) {
            const way = index % 2 ? 1 : -1;
            Rune.dab(ctx, x + sway(s) + way * 3.2, y + s, 6.4, 3, way * 0.7, Rune.noise(seed + index * 1.3) > 0.7 ? Theme.mossLight : Theme.moss);
        }
    }

    // A bough or a root along the quadratic curve from `a` through `c` to `b`, `from` wide at `a`
    // and `to` at `b`. The light catches its lower side when `under`, its upper side otherwise.
    function bough(ctx, a, c, b, from, to, under) {
        const way = under ? 1 : -1;
        const lit = (point, wide) => [point[0], point[1] + way * wide * 0.22];
        Rune.taper(ctx, a, c, b, from, to, Theme.woodDeep);
        Rune.taper(ctx, lit(a, from), lit(c, (from + to) / 2), lit(b, to), from * 0.42, to * 0.42, Theme.bark);
    }

    // A patch of moss about (x, y), `wide` by `tall`: dark cushions that run into each other, paler
    // ones over them and a few specks of light.
    function mossPatch(ctx, x, y, wide, tall, seed) {
        const count = Math.round(wide * tall / 110);
        const layers = [[Theme.mossDeep, 1, 1], [Theme.moss, 0.6, 0.8], [Theme.mossLight, 0.06, 0.4]];
        layers.forEach(([color, share, grow], layer) => {
            for (let index = 0; index < count * share; index++) {
                const key = seed + index * 1.31 + layer * 17;
                const turn = 2 * Math.PI * Rune.noise(key);
                const out = Math.sqrt(Rune.noise(key + 1)) * (1 - 0.18 * layer);
                const size = (12 + 12 * Rune.noise(key + 2)) * grow;
                Rune.dab(ctx, x + Math.cos(turn) * out * wide / 2 - layer * 3, y + Math.sin(turn) * out * tall / 2 - layer * 3, size, size * 0.66, (Rune.noise(key + 3) - 0.5) * 0.9, color);
            }
        });
    }

    // An old trunk standing up the left of a canvas `height` tall, its far side off the screen: it
    // leans one way then the other as it rises, swells into a burl, spreads into the canopy at the
    // top and into arching roots at its foot, and wears moss on the side of the glade.
    function trunk(ctx, height, seed) {
        // The canvas is painted once before it is laid out.
        if (height <= 0)
            return;
        const burl = height * (0.5 + 0.12 * Rune.noise(seed));
        const edge = y => {
            const s = height - y;
            return 128 + 36 * Math.sin(s / 270 + seed) + 13 * Math.sin(s / 97 + seed * 1.7) + 5 * Math.sin(s / 29 + seed * 3) + 130 * Math.exp(-s / 95) + 110 * Math.exp(-y / 170) + 28 * Math.exp(-(((y - burl) / 70) ** 2));
        };

        // The great bough leaves behind the trunk and is lost in the canopy; creepers hang from it.
        const fork = height * 0.33;
        const great = [[edge(fork) - 70, fork + 30], [edge(fork) + 110, fork - 40], [edge(fork) + 250, 70]];
        bough(ctx, great[0], great[1], great[2], 86, 40, true);
        Rune.arc(great[0], great[1], great[2], 8).slice(3, 8).forEach((point, index) => creeper(ctx, point[0], point[1] + 14, 40 + 110 * Rune.noise(seed + index * 2.9), seed + index * 7));

        // The roots arch out of the trunk and into the meadow.
        const roots = [[[edge(height - 190) - 40, height - 170], [edge(height - 190) + 150, height - 180], [edge(height) + 90, height + 10], 54, 26], [[edge(height - 90) - 40, height - 70], [edge(height - 90) + 110, height - 90], [edge(height) + 170, height + 6], 40, 16]];
        for (const [a, c, b, from, to] of roots)
            bough(ctx, a, c, b, from, to, false);

        ctx.beginPath();
        ctx.moveTo(-2, -2);
        for (let y = -2; y <= height + 2; y += 3)
            ctx.lineTo(edge(y), y);
        ctx.lineTo(-2, height + 2);
        ctx.closePath();
        // Round in the light of the glade, its far side in shadow.
        const body = ctx.createLinearGradient(0, 0, edge(height / 2), 0);
        body.addColorStop(0, Theme.stoneDeep);
        body.addColorStop(0.45, Theme.woodDeep);
        body.addColorStop(0.9, Theme.bark);
        body.addColorStop(1, Theme.woodDeep);
        ctx.fillStyle = body;
        ctx.fill();

        // The ridges of the bark wind up the trunk, which twists as it grows.
        ctx.lineCap = "round";
        for (let index = 0; index < 13; index++) {
            const from = height * 0.4 * Rune.noise(seed + index * 2.3);
            const to = height * (0.7 + 0.3 * Rune.noise(seed + index * 3.1));
            const ridge = (shift, width, color) => {
                ctx.beginPath();
                for (let y = from; y <= to; y += 6) {
                    const across = 0.08 + 0.84 * (index + 0.6 * Rune.noise(seed + index * 1.7)) / 13 + 0.1 * Math.sin(y / 210 + index * 0.7 + seed);
                    ctx.lineTo(edge(y) * Math.min(0.97, Math.max(0.03, across)) + 4 * Math.sin(y / 23 + index) + shift, y);
                }
                ctx.lineWidth = width;
                ctx.strokeStyle = color;
                ctx.stroke();
            };
            ridge(2, 1.4, Theme.faded(Theme.woodLight, 0.07 + 0.1 * index / 13));
            ridge(0, 2.2, Theme.faded(Theme.stoneDeep, 0.6));
        }

        // The light of the glade along the inner edge sets the trunk off the dark behind it.
        ctx.beginPath();
        for (let y = -2; y <= height + 2; y += 3)
            ctx.lineTo(edge(y) - 1.5, y);
        ctx.lineWidth = 2;
        ctx.strokeStyle = Theme.faded(Theme.woodLight, 0.28);
        ctx.stroke();

        mossPatch(ctx, edge(burl) - 16, burl - 8, 74, 190, seed + 3);
        mossPatch(ctx, edge(height * 0.8) - 22, height * 0.79, 60, 120, seed + 5);
        mossPatch(ctx, great[1][0] - 30, great[1][1] + 8, 120, 34, seed + 8);
        mossPatch(ctx, roots[0][1][0] - 30, roots[0][1][1] + 10, 110, 30, seed + 11);
        mossPatch(ctx, roots[1][1][0], roots[1][1][1] + 16, 90, 24, seed + 14);
    }

    Connections {
        target: Theme
        function onPaletteChanged() {
            left.requestPaint();
            right.requestPaint();
            canopy.requestPaint();
            ground.requestPaint();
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
            frame.trunk(ctx, height, 2);
        }
    }

    // The right trunk is another one seen in a mirror.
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
            frame.trunk(ctx, height, 6.4);
        }
    }

    // The canopy hides where the trunks and their boughs leave the screen: three depths of
    // foliage, the furthest the palest and the lowest, in bloom on the right, with creepers
    // hanging between them.
    Canvas {
        id: canopy
        width: parent.width
        height: frame.canopyDepth

        onWidthChanged: requestPaint()

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            // How low the foliage hangs at `x`: lowest over the trunks.
            const reach = x => 34 + 190 * (Math.exp(-x / 360) + Math.exp(-(width - x) / 360));
            // One depth of foliage, which hangs `scale` times as low: clumps `pitch` apart or so,
            // each one a round lobe whose sides ease into the foliage about it, ragged with
            // leaves along the hem, some of which catch the light.
            const foliage = (scale, pitch, seed, fill, speck) => {
                const clumps = [];
                for (let x = -pitch, index = 0; x < width + pitch; index++) {
                    const key = seed + index * 1.7;
                    const radius = pitch * (0.75 + 0.6 * Rune.noise(key + 1));
                    clumps.push([x, reach(x) * scale * (0.6 + 0.4 * Rune.noise(key)) - radius, radius]);
                    x += pitch * (0.5 + 0.7 * Rune.noise(key + 2));
                }
                // How low the foliage hangs, every `grain` pixels from the left edge.
                const grain = 3;
                const lows = [];
                for (let x = 0; x <= width + grain; x += grain)
                    lows.push(reach(x) * scale * 0.5);
                for (let index = 0; index < clumps.length; index++) {
                    const centre = clumps[index][0];
                    const top = clumps[index][1];
                    const radius = clumps[index][2];
                    const first = Math.max(0, Math.ceil((centre - 2.2 * radius) / grain));
                    const last = Math.min(lows.length - 1, Math.floor((centre + 2.2 * radius) / grain));
                    for (let slot = first; slot <= last; slot++) {
                        const off = Math.abs(slot * grain - centre) / radius;
                        const ease = (off - 1) / 1.2;
                        const level = reach(slot * grain) * scale * 0.5;
                        const low = off < 1 ? top + radius * Math.sqrt(1 - off * off) : top + (level - top) * ease * ease * (3 - 2 * ease);
                        if (low > lows[slot])
                            lows[slot] = low;
                    }
                }
                const hem = x => lows[Math.max(0, Math.min(lows.length - 1, Math.round(x / grain)))];
                ctx.beginPath();
                ctx.moveTo(-2, -2);
                for (let slot = 0; slot < lows.length; slot++)
                    ctx.lineTo(slot * grain, lows[slot]);
                ctx.lineTo(width + 2, -2);
                ctx.closePath();
                ctx.fillStyle = fill;
                ctx.fill();
                for (let x = 3, index = 0; x < width; index++) {
                    const key = seed + index * 2.3;
                    Rune.dab(ctx, x, hem(x) - 1, 15, 7, Math.PI / 2 + 1.8 * (Rune.noise(key) - 0.5), fill);
                    if (index % 4 === 0)
                        Rune.dab(ctx, x, hem(x) - 9 - 26 * Rune.noise(key + 1), 11, 5, 3 * Rune.noise(key + 2), speck);
                    x += 6 + 8 * Rune.noise(key + 3);
                }
            };
            // The far foliage turns from leaf to bloom towards the right.
            const turning = (from, to) => {
                const across = ctx.createLinearGradient(0, 0, width, 0);
                across.addColorStop(0, from);
                across.addColorStop(0.5, from);
                across.addColorStop(0.85, to);
                across.addColorStop(1, to);
                return across;
            };

            foliage(1.22, 52, 3, turning(Theme.leafLight, Theme.bloom), turning(Qt.lighter(Theme.leafLight, 1.25), Qt.lighter(Theme.bloom, 1.2)));
            for (let index = 0; index < width / 130; index++) {
                const x = width * Rune.noise(index * 4.7 + 1);
                frame.creeper(ctx, x, reach(x) * 0.6, 50 + 120 * Rune.noise(index * 2.9 + 5) * Math.min(1, reach(x) / 110), index * 3.1);
            }
            foliage(0.92, 44, 40, Theme.leaf, Theme.faded(Theme.leafLight, 0.7));
            foliage(0.6, 38, 90, Theme.leafDeep, Theme.leaf);
        }
    }

    // The meadow covers the feet of the trunks.
    Canvas {
        id: ground
        y: parent.height - height
        width: parent.width
        height: frame.groundDepth

        onWidthChanged: requestPaint()

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            const tones = {
                stone: Theme.stoneTones,
                moss: Theme.mossTones,
                rune: Theme.runeTones
            };
            const level = height - 8;
            const lie = x => level + 7 - 3 * Math.sin(x / 61 + 1);

            // The turf closes over the ground under the blades.
            const turf = ctx.createLinearGradient(0, height - 30, 0, height);
            turf.addColorStop(0, Theme.faded(Theme.mossDeep, 0));
            turf.addColorStop(1, Theme.mossDeep);
            ctx.fillStyle = turf;
            ctx.fillRect(0, height - 30, width, 30);

            Rune.waystone(ctx, width * 0.2, level - 76, 42, 76, 4, tones);
            Rune.waystone(ctx, width * 0.815, level - 98, 54, 98, 17, tones);

            // Broad blades grow tall at the feet of the trees.
            for (let index = 0; index < 22; index++) {
                const near = 20 + 250 * Rune.noise(index * 2.7 + 3);
                const x = index % 2 ? near : width - near;
                const tall = 50 + 80 * Rune.noise(index * 1.9 + 6);
                const lean = (Rune.noise(index * 3.3 + 1) - 0.5) * tall * 1.1;
                Rune.taper(ctx, [x, height], [x + lean * 0.15, height - tall * 0.7], [x + lean, height - tall], 6, 1, index % 3 ? Theme.grassTones.mid : Theme.mossDeep);
            }

            Rune.grass(ctx, 0, width, lie, 30, 2.6, 21, Theme.grassTones);
            for (let index = 0; index < width / 80; index++) {
                const x = width * Rune.noise(index * 6.1 + 2);
                Rune.flower(ctx, x, lie(x), 22 + 26 * Rune.noise(index * 1.7), 10 * (Rune.noise(index * 2.3) - 0.5), 7 + 2 * Rune.noise(index), Theme.moss, index % 2 ? Theme.petal : Theme.petalPale, Theme.lampCore);
            }
            Rune.grass(ctx, 0, width, lie, 17, 3.4, 33, Theme.grassTones);
        }
    }

    Fireflies {
        anchors.fill: parent
        running: frame.shown > 0
    }
}
