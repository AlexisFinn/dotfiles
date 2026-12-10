import QtQuick
import "Rune.js" as Rune

// The cottage, as tall as the bar: its content on a plank wall warmed by lamplight, between two
// stone posts, under the slate roof whose eaves sweep up into scrolls.
Item {
    id: root

    default property alias content: row.data

    // How far the roof reaches past each post, how wide a post is, and where the eaves hang.
    readonly property int overhang: 26
    readonly property int post: 7
    readonly property int eave: 17
    readonly property int margin: 7
    property int padding: 13

    implicitWidth: row.implicitWidth + 2 * (margin + overhang + post + padding)
    implicitHeight: Theme.barHeight

    Canvas {
        id: house
        anchors.fill: parent

        onWidthChanged: requestPaint()

        Connections {
            target: Theme
            function onPaletteChanged() {
                house.requestPaint();
            }
        }

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            const left = root.margin + root.overhang;
            const wide = width - 2 * left;
            const top = root.eave + 1;

            ctx.fillStyle = Theme.faded(Theme.woodDeep, 0.95);
            ctx.fillRect(left, top, wide, height - top);
            ctx.fillStyle = Theme.faded(Theme.wood, 0.5);
            for (let plank = left + root.post + 9; plank < left + wide - root.post - 4; plank += 13)
                ctx.fillRect(plank, top, 1, height - top);
            ctx.save();
            ctx.beginPath();
            ctx.rect(left, top, wide, height - top);
            ctx.clip();
            Rune.glow(ctx, width / 2, height + 4, wide * 0.5, Theme.lamp, 0.42);
            ctx.restore();

            // The posts: a shaft between a base and a head, lit from the left.
            for (const x of [left, left + wide - root.post]) {
                ctx.fillStyle = Theme.stoneLight;
                ctx.fillRect(x, top, root.post, height - top);
                ctx.fillStyle = Theme.faded(Theme.stoneDeep, 0.6);
                ctx.fillRect(x + root.post * 0.55, top, root.post * 0.45, height - top);
                ctx.fillStyle = Qt.lighter(Theme.stoneLight, 1.35);
                ctx.fillRect(x, top, 1, height - top);
                ctx.fillStyle = Qt.lighter(Theme.stoneLight, 1.15);
                ctx.fillRect(x - 1.5, top + 3, root.post + 3, 2.4);
                ctx.fillRect(x - 1.5, height - 4, root.post + 3, 4);
            }

            const roof = {
                rise: 14,
                overhang: root.overhang,
                lift: 8,
                depth: 4.5,
                board: 2.2,
                curl: 4.2,
                rows: 4.6,
                tile: Theme.tile,
                tileDeep: Theme.tileDeep,
                edge: Theme.board,
                gold: Theme.gold
            };
            const roofX = root.margin;
            const roofWidth = width - 2 * root.margin;
            Rune.roof(ctx, roofX, root.eave, roofWidth, roof);
            Rune.moss(ctx, Rune.roofTop(roofX, root.eave, roofWidth, roof, 0.3, 0.62), 3.8, 3, Theme.mossTones, 4);
            Rune.moss(ctx, Rune.roofTop(roofX, root.eave, roofWidth, roof, 1.45, 1.66), 3, 8, Theme.mossTones, 3);

            // The round window in the gable.
            const windowY = root.eave - 2.6;
            Rune.glow(ctx, width / 2, windowY, 13, Theme.lamp, 0.55);
            Rune.dab(ctx, width / 2, windowY, 8.4, 8.4, 0, Theme.board);
            Rune.dab(ctx, width / 2, windowY, 6, 6, 0, Theme.lampCore);
            ctx.fillStyle = Theme.woodDeep;
            ctx.fillRect(width / 2 - 0.5, windowY - 3, 1, 6);
            ctx.fillRect(width / 2 - 3, windowY - 0.5, 6, 1);
        }
    }

    Row {
        id: row
        x: root.margin + root.overhang + root.post + root.padding
        y: root.eave + 3
        height: parent.height - y
        spacing: 10
    }
}
