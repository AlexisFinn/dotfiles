import QtQuick
import "Rune.js" as Rune

// A small rune swirl: carved in the stone when `carved`, and aglow in `tones` over the first
// `lit` (0 to 1) of its way, under a halo `halo` wide.
Canvas {
    id: root

    property real lit: 0
    property var tones: Theme.runeTones
    property bool carved: true
    property real halo: 0
    property real stroke: 1.5
    property real turns: 1.6

    implicitWidth: 17
    implicitHeight: 17

    onLitChanged: requestPaint()
    onTonesChanged: requestPaint()
    onHaloChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        Rune.rune(ctx, width / 2, height / 2, width / 2 - 3, lit, {
            turns: root.turns,
            start: 2.3,
            width: root.stroke,
            groove: carved ? Theme.faded(Theme.stoneDeep, 0.95) : null,
            edge: Theme.faded(Theme.stoneLight, 0.4),
            tones: root.tones,
            halo: root.halo
        });
    }
}
