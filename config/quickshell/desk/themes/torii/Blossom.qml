import QtQuick
import "Torii.js" as Torii

// What a twig bears: nothing but a ring where a bud will come (`stage` 0), a closed bud (1) or
// a cluster of open blossom (2), painted in `tones` ({ deep, mid, pale }). It grows with its
// width.
Canvas {
    id: root

    property int stage: 0
    property var tones: Theme.blossom
    property real seed: 1

    implicitWidth: 18
    implicitHeight: 18

    // How large it is drawn, 1 at its implicit size.
    readonly property real grown: width / 18

    onStageChanged: requestPaint()
    onTonesChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d");
        const centre = width / 2;
        ctx.reset();
        if (stage === 2) {
            Torii.cluster(ctx, centre + 0.5 * grown, centre + 0.5 * grown, 5.6 * grown, seed, tones);
        } else if (stage === 1) {
            Torii.bud(ctx, centre, centre, 6.4 * grown, tones);
        } else {
            ctx.beginPath();
            ctx.arc(centre, centre, 2.2 * grown, 0, 2 * Math.PI);
            ctx.lineWidth = 1;
            ctx.strokeStyle = Theme.faded(Theme.iceDeep, 0.6);
            ctx.stroke();
        }
    }
}
