import QtQuick
import "Jelly.js" as Jelly

// The tentacles that hang down one side of the great jellyfish: wavy strands of light, yellow at
// the top and magenta at their tips, the longest of which runs the whole height along the line
// `edge` in from the left, among motes of light. `mirrored` draws them for the right side.
Canvas {
    id: tentacles

    property real edge: 40
    property bool mirrored: false

    // Each strand: how far from the edge it hangs, how much of the height it runs, how wide it
    // sways, the length of a wave and where it starts in it, and its thickness.
    readonly property var strands: [[0, 1, 5, 66, 0, 2.2], [-11, 0.86, 7, 54, 2.1, 1.7], [-22, 0.62, 8, 46, 4.2, 1.4], [8, 0.3, 3, 40, 1, 1.2]]

    onHeightChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        if (mirrored) {
            ctx.translate(width, 0);
            ctx.scale(-1, 1);
        }
        const light = Jelly.fade(ctx, 0, 0, 0, height, [Theme.yellow, Theme.orange, Theme.pink, Theme.magenta, Theme.magenta]);
        const reach = height - 8;
        ctx.strokeStyle = light;
        ctx.fillStyle = light;
        ctx.lineCap = "round";
        ctx.lineJoin = "round";
        for (let index = 0; index < strands.length; index++) {
            const strand = strands[index];
            ctx.beginPath();
            Jelly.strand(ctx, edge + strand[0], 0, reach * strand[1], strand[2], strand[3], strand[4]);
            ctx.lineWidth = strand[5];
            ctx.stroke();
        }
        Jelly.motes(ctx, 2, height * 0.3, edge - 6, height * 0.7 - 4, 16, 4.5, 11);
    }
}
