import QtQuick
import "Vine.js" as Vine

// A translucent dark pane with the vine on its outline: all round it, or along one stretch
// that ends in a bud. A blossom may open at its top left corner. `alert` turns the keyline and
// the flowers red.
Item {
    id: bower

    default property alias content: inside.data

    // How far the pane sits inside the bower, leaving room for the vine and the shadow.
    property int margin: 18
    property int radius: 20

    // The stretch the vine covers, as distances along the outline of the pane, clockwise:
    // `vineBack` before the left end of its top side, so up its left side, and `vineAhead`
    // after it. The whole outline when `vineAhead` is negative.
    property real vineBack: 0
    property real vineAhead: -1
    property real wave: 46
    property real leafLength: 15

    // The radius of the blossom at the top left corner; none at 0.
    property real bloom: 0
    property bool alert: false

    Rectangle {
        x: pane.x + 2
        y: pane.y + 4
        width: pane.width
        height: pane.height
        radius: bower.radius
        color: "black"
        opacity: 0.35
    }

    Rectangle {
        id: pane
        anchors.fill: parent
        anchors.margins: bower.margin
        radius: bower.radius
        color: Theme.faded(Theme.background, 0.9)
        border.width: 1
        border.color: Theme.faded(Theme.ink, 0.9)
    }

    Rectangle {
        anchors.fill: pane
        anchors.margins: 2
        radius: bower.radius - 2
        color: bower.alert ? Theme.faded(Theme.alertDeep, 0.1) : "transparent"
        border.width: 1
        border.color: bower.alert ? Theme.faded(Theme.alert, 0.6) : Theme.faded(Theme.leaf, 0.38)
    }

    Canvas {
        id: garland
        anchors.fill: parent

        readonly property string look: [width, height, bower.alert, bower.bloom, bower.vineBack, bower.vineAhead].join()
        onLookChanged: requestPaint()

        Connections {
            target: Theme
            function onPaletteChanged() {
                garland.requestPaint();
            }
        }

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            // The vine runs just outside the edge of the pane.
            const reach = 2;
            const m = bower.margin - reach;
            const outline = Vine.roundedRectPath(m, m, width - 2 * m, height - 2 * m, bower.radius + reach);
            const whole = bower.vineAhead < 0;
            // A stretch ends where its two stems cross.
            const half = bower.wave / 2;
            const path = whole ? outline : Vine.stretch(outline, -bower.vineBack, Math.round((bower.vineBack + bower.vineAhead) / half) * half);
            Vine.vine(ctx, path, {
                wave: whole ? Vine.fittedWave(outline.length, bower.wave) : bower.wave,
                amplitude: bower.leafLength * 0.21,
                leafLength: bower.leafLength,
                leafWidth: bower.leafLength * 0.155,
                weight: bower.leafLength / 13,
                pale: Theme.stem,
                mid: Theme.stemDeep,
                light: Theme.leaf,
                dark: Theme.leafDeep,
                deep: Theme.leafShade
            });
            const tint = bower.alert ? Theme.alert : Theme.petal;
            const tintDeep = bower.alert ? Theme.alertDeep : Theme.petalDeep;
            if (!whole) {
                const tip = path.at(path.length);
                Vine.bud(ctx, tip.x, tip.y, 1.9, tint);
            }
            if (bower.bloom > 0) {
                const r = bower.bloom;
                const corner = outline.at(-(bower.radius + reach) * Math.PI / 4);
                Vine.leaf(ctx, corner.x, corner.y, -0.2, r * 1.9, r * 0.26, 0.9, Theme.leaf, Theme.leafDeep, Theme.stem);
                Vine.leaf(ctx, corner.x, corner.y, Math.PI / 2 + 0.2, r * 1.7, r * 0.26, -0.9, Theme.leafDeep, Theme.leafShade, Theme.stem);
                Vine.blossom(ctx, corner.x, corner.y, r, tint, tintDeep, Theme.heart, 0.3);
            }
        }
    }

    Item {
        id: inside
        anchors.fill: pane
    }
}
