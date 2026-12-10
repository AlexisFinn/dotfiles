import QtQuick
import "Vine.js" as Vine

// What grows on a workspace: a closed bud (`stage` 0), a pair of leaves (1) or an open blossom
// (2). `level` dims the blossom, `tint` and `tintDeep` colour its petals.
Canvas {
    id: root

    property int stage: 0
    property real level: 1
    property color tint: Theme.petal
    property color tintDeep: Theme.petalDeep

    implicitWidth: 16
    implicitHeight: 16

    onStageChanged: requestPaint()
    onTintChanged: requestPaint()

    opacity: stage === 2 ? level : 1

    Connections {
        target: Theme
        function onPaletteChanged() {
            root.requestPaint();
        }
    }

    onPaint: {
        const ctx = getContext("2d");
        const centre = width / 2;
        ctx.reset();
        if (stage === 2) {
            Vine.blossom(ctx, centre, centre, 7, tint, tintDeep, Theme.heart, 0);
        } else if (stage === 1) {
            const quarter = Math.PI / 2;
            Vine.leaf(ctx, centre - 0.5, centre + 6, -quarter - 0.5, 11, 1.9, 0.8, Theme.leafDeep, Theme.leafShade, Theme.stem);
            Vine.leaf(ctx, centre + 0.5, centre + 6, -quarter + 0.5, 11, 1.9, -0.8, Theme.leaf, Theme.leafDeep, Theme.stem);
        } else {
            ctx.beginPath();
            ctx.arc(centre, centre, 2.2, 0, 2 * Math.PI);
            ctx.lineWidth = 1;
            ctx.strokeStyle = Theme.faded(Theme.leaf, 0.55);
            ctx.stroke();
        }
    }
}
