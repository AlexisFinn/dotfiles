import QtQuick
import "Lofi.js" as Lofi

// One bulb of the string: a hollow socket (`stage` 0), an unlit bead (1) or a lit bulb (2),
// which glows when `halo` is set. `tint` and `tintDeep` colour the lit bulb, `radius` sizes it:
// the halo reaches 3.2 radii from the centre, which a larger bulb needs a larger canvas for.
Canvas {
    id: root

    property int stage: 0
    property bool halo: false
    property color tint: Theme.glow
    property color tintDeep: Theme.glowDeep
    property real radius: 4.6

    implicitWidth: 26
    implicitHeight: 26

    onStageChanged: requestPaint()
    onHaloChanged: requestPaint()
    onTintChanged: requestPaint()
    onRadiusChanged: requestPaint()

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
            Lofi.bulb(ctx, centre, centre, radius, true, tint, tintDeep, halo ? 1 : 0);
        } else if (stage === 1) {
            Lofi.bulb(ctx, centre, centre, radius - 0.6, false, Theme.unlit, Theme.unlitDeep, 0);
        } else {
            ctx.beginPath();
            ctx.arc(centre, centre, 2.4, 0, 2 * Math.PI);
            ctx.lineWidth = 1;
            ctx.strokeStyle = Theme.faded(Theme.duskDeep, 0.6);
            ctx.stroke();
        }
    }
}
