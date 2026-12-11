import QtQuick
import "Shards.js" as Shards

// One jaw of the launcher: a gum of facets and a row of long white teeth, the same on both
// halves. The upper one is in the tones of the skull and its teeth point down; the `lower`
// one is in the reds of the throat, narrows towards the chin, and its teeth point up. The
// teeth of the two jaws stand half a tooth apart, so that they mesh when the mouth shuts.
Canvas {
    id: root

    property bool lower: false
    // How deep the gum is, and how long the longest tooth.
    property int gum: 20
    property int reach: 44
    readonly property int pitch: 32

    // Where the teeth take root, from the top of the jaw.
    readonly property int line: lower ? reach : gum

    height: gum + reach

    Connections {
        target: Theme
        function onPaletteChanged() {
            root.requestPaint();
        }
    }

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        const count = Math.floor((width - 40) / pitch / 2) * 2 + (lower ? 0 : 1);
        if (lower) {
            ctx.save();
            ctx.beginPath();
            ctx.moveTo(0, reach);
            ctx.lineTo(width, reach);
            ctx.lineTo(width - gum * 1.6, height);
            ctx.lineTo(gum * 1.6, height);
            ctx.closePath();
            ctx.clip();
            Shards.band(ctx, 0, reach, width, gum, 40, false, true, Shards.dice(11), [Theme.bloodDeep, Theme.blood, Theme.blood, Theme.redDeep], Theme.red, 0.14, Theme.joint);
            ctx.restore();
            Shards.teeth(ctx, width, reach + 1, count, pitch, -reach, 5, Theme.bone, Theme.boneShade, Theme.joint);
        } else {
            Shards.band(ctx, 0, 0, width, gum, 40, false, true, Shards.dice(3), [Theme.petrolDeep, Theme.petrol, Theme.petrol, Theme.tealDeep], Theme.tealMid, 0.14, Theme.joint);
            Shards.teeth(ctx, width, gum - 1, count, pitch, reach, 8, Theme.bone, Theme.boneShade, Theme.joint);
        }
    }
}
