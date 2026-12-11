import QtQuick
import qs.services.launcher
import "Torii.js" as Torii

// The launcher: a shrine gate under the snow, with the matches on a scroll that hangs between its
// posts. The gate goes up as `shown` goes from 0 to 1: its posts come out of the snow, its lintel
// drops onto their heads and sheds its snow at the blow, then the scroll unrolls from the tie
// beam while a bough in blossom swings in over the corner and a wanderer walks up to the gate.
// It comes down the same way backwards.
Item {
    id: shrine
    width: 720
    height: Launcher.hasList ? 696 : 318 + scroll.messageRoom

    // How dark the screen goes behind the launcher.
    readonly property real backdrop: 0.35
    readonly property int rowHeight: 44

    readonly property int openDuration: 460
    readonly property int closeDuration: 240

    // How far the gate has gone up: 0 nothing but snow, 1 standing.
    property real shown: 1

    // `shown` slows down as it nears 1; this is the time gone by, from 0 to 1 at an even pace.
    readonly property real clock: 1 - Math.pow(1 - shown, 1 / 3)

    // How far a part has come, when it moves while the clock goes from `from` to `to`.
    function during(from: real, to: real): real {
        return Math.max(0, Math.min(1, (clock - from) / (to - from)));
    }

    // The same, for a part that slows down as it arrives.
    function settling(from: real, to: real): real {
        return 1 - Math.pow(1 - during(from, to), 3);
    }

    readonly property real banked: settling(0, 0.15)
    readonly property real raised: settling(0, 0.42)
    // The lintel falls faster and faster, and the gate gives a little under the blow.
    readonly property real dropped: Math.pow(during(0.24, 0.54), 2)
    readonly property real blow: Math.sin(Math.PI * during(0.54, 0.7))
    readonly property real unrolled: settling(0.38, 0.94)
    readonly property real swung: settling(0.5, 1)
    readonly property real walked: during(0, 1)

    // The gate: its lintel spans the whole width and its posts stand `inset` in from the
    // sides; the tie beam, `tie` below the top of the gate, closes the top of the pane.
    // Snow lies up to `drift` deep along the ground, whose level is `ground`.
    readonly property int gateTop: 30
    readonly property int sag: 14
    readonly property int lintel: 22
    readonly property int inset: 58
    readonly property int post: 26
    readonly property int tie: 70
    readonly property int tieDepth: 16
    readonly property int drift: 27
    readonly property real ground: height - 1.5
    readonly property int tieTop: gateTop + tie

    readonly property var timbers: ({
            sag,
            lintel,
            slant: 12,
            inset,
            post,
            lean: 5,
            tie,
            tieDepth,
            tieOut: 28,
            timber: Theme.timber,
            light: Theme.timberLight,
            deep: Theme.timberDeep
        })

    // How deep the snow lies on the ground at `x`: heaped against the feet of the posts, and
    // thinning out to nothing `bleed` beyond each side of the launcher.
    function snowAt(x) {
        const ends = Math.max(0, Math.min(1, (x + bleed) / 110, (width + bleed - x) / 110));
        const foot = Math.min(Math.abs(x - inset - post / 2), Math.abs(x - width + inset + post / 2));
        return ends * ends * (3 - 2 * ends) * (15 + 8 * Math.exp(-foot / 45) + 2.5 * Math.sin(x / 31 + 2) + 1.5 * Math.sin(x / 11 + 5));
    }

    // How far the drawing may spill out of the launcher: the snow and the wanderer on the left,
    // the blossom in the top right corner.
    readonly property int bleed: 90

    Connections {
        target: Theme
        function onPaletteChanged() {
            posts.requestPaint();
            beam.requestPaint();
            snow.requestPaint();
            wanderer.requestPaint();
        }
    }

    Item {
        id: gate
        y: 3 * shrine.blow
        width: parent.width
        height: parent.height

        Canvas {
            id: posts
            y: (1 - shrine.raised) * (parent.height - shrine.gateTop)
            width: parent.width
            height: parent.height

            onHeightChanged: requestPaint()

            onPaint: {
                const ctx = getContext("2d");
                ctx.reset();
                const o = shrine.timbers;
                Torii.gatePosts(ctx, 0, shrine.gateTop, width, height - shrine.gateTop - 3, o);
                // Snow on the ends of the tie beam, which stick out of the posts.
                Torii.snowOn(ctx, o.inset - o.tieOut, o.inset + 3, () => shrine.tieTop, 5, 5, Theme.snow, Theme.snowShade);
                Torii.snowOn(ctx, width - o.inset - 3, width - o.inset + o.tieOut, () => shrine.tieTop, 5, 7.5, Theme.snow, Theme.snowShade);
            }
        }

        ShrineScroll {
            id: scroll
            x: shrine.inset + shrine.post - 5
            y: posts.y + shrine.tieTop + 4
            width: parent.width - 2 * x
            height: parent.height - shrine.tieTop - 9
            unrolled: shrine.unrolled
            rowHeight: shrine.rowHeight
            headroom: shrine.tieDepth + 12
            footroom: shrine.drift - 2
        }

        Item {
            id: crossbeam
            y: -(1 - shrine.dropped) * 260
            width: parent.width
            height: shrine.tieTop + 6
            opacity: shrine.during(0.24, 0.32)

            Canvas {
                id: beam
                width: parent.width
                height: shrine.gateTop + shrine.sag + shrine.lintel + 4

                onPaint: {
                    const ctx = getContext("2d");
                    ctx.reset();
                    Torii.gateLintel(ctx, 0, shrine.gateTop, width, shrine.timbers);
                    Torii.snowOn(ctx, 2, width - 2, Torii.lintelEdge(0, width, shrine.gateTop, shrine.sag), 11, 2, Theme.snow, Theme.snowShade);
                }
            }

            // What is asked, on the tablet that hangs from the lintel down to the tie beam.
            Rectangle {
                id: tablet
                anchors.horizontalCenter: parent.horizontalCenter
                y: shrine.gateTop + shrine.sag + shrine.lintel - 6
                width: Math.max(220, header.width + 60)
                height: shrine.tie - shrine.sag - shrine.lintel + 12
                radius: 3
                color: Theme.timberDeep
                border.width: 1
                border.color: Theme.faded(Theme.ice, 0.5)

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 4
                    radius: 2
                    color: "transparent"
                    border.width: 1
                    border.color: Theme.faded(Theme.crimson, 0.55)
                }

                Text {
                    id: header
                    anchors.centerIn: parent
                    width: Math.min(implicitWidth, 420)
                    elide: Text.ElideRight
                    text: Launcher.menu ? Launcher.menu.prompt : "Applications"
                    font.family: Theme.labelFont
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                    font.capitalization: Font.AllUppercase
                    font.letterSpacing: 3
                    color: Theme.snow
                }
            }
        }
    }

    // The bough swings in about the corner it hangs from.
    ShrineBough {
        x: shrine.width - reach
        y: -bleed
        bleed: 40
        drop: shrine.height - 40
        transformOrigin: Item.TopRight
        rotation: -14 * (1 - shrine.swung)
        opacity: shrine.during(0.5, 0.75)
    }

    // The wanderer walks up the snow to the left post, in the pale light of the mist.
    Canvas {
        id: wanderer

        readonly property real stride: 80 * (1 - shrine.walked)
        readonly property real feet: 27 - stride

        x: 9 - 32 - stride
        y: shrine.ground - shrine.snowAt(feet) + 1 - height + 6 - 1.5 * Math.abs(Math.sin(shrine.walked * Math.PI * 5)) * (shrine.walked < 1 ? 1 : 0)
        width: 100
        height: 96
        opacity: shrine.during(0, 0.25)

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            const mist = ctx.createRadialGradient(50, 60, 4, 50, 60, 46);
            mist.addColorStop(0, Theme.faded(Theme.ice, 0.62));
            mist.addColorStop(1, Theme.faded(Theme.ice, 0));
            ctx.beginPath();
            ctx.arc(50, 60, 46, 0, 2 * Math.PI);
            ctx.fillStyle = mist;
            ctx.fill();
            Torii.wanderer(ctx, 32, height - 6, 1.8, Theme.timberDeep, Theme.snow);
        }
    }

    // The snow on the ground buries the feet of the posts, the end of the scroll and the feet
    // of the wanderer, under a few petals.
    Canvas {
        id: snow
        x: -shrine.bleed
        y: parent.height - height + (1 - shrine.banked) * height
        width: parent.width + 2 * shrine.bleed
        height: shrine.drift + 6

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            ctx.translate(shrine.bleed, height - shrine.height);
            const tones = Theme.blossom;
            Torii.bank(ctx, -shrine.bleed, shrine.width + shrine.bleed, shrine.ground, shrine.snowAt, Theme.snow, Theme.snowShade);
            for (let index = 0; index < 9; index++) {
                const x = shrine.width * (0.3 + 0.68 * Torii.noise(index * 2.3 + 4));
                Torii.dab(ctx, x, shrine.ground - shrine.snowAt(x) + 5 + 5 * Torii.noise(index + 9), 5.4, 2.6, Torii.noise(index) * 3, index % 3 ? tones.mid : tones.deep);
            }
        }
    }

    SnowPuff {
        x: 10
        y: shrine.gateTop
        width: parent.width - 20
        height: 90
        spent: Launcher.open ? shrine.during(0.54, 1) : 0
    }
}
