import QtQuick
import "Lofi.js" as Lofi

// The backing of a card: a dark pane with a dusk keyline standing `pad` inside the item, which
// leaves room for its shadow and its halo. A lamp at (`lampX`, `lampY`) washes the pane with
// `tint` as far as `reach`; `ringed` haloes its rim in the same tint.
Canvas {
    id: root

    property int pad: 10
    property real radius: 12
    property real lampX: width / 2
    property real lampY: pad
    property real reach: 0
    property real wash: 0.2
    property color tint: Theme.glowDeep
    property bool ringed: false

    readonly property string look: [width, height, pad, radius, lampX, lampY, reach, wash, tint, ringed].join()
    onLookChanged: requestPaint()

    Connections {
        target: Theme
        function onPaletteChanged() {
            root.requestPaint();
        }
    }

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        Lofi.pane(ctx, pad, pad, width - 2 * pad, height - 2 * pad, {
            radius: radius,
            fill: Theme.faded(Theme.background, 0.94),
            edge: ringed ? Theme.faded(tint, 0.8) : Theme.faded(Theme.duskDeep, 0.5),
            light: Theme.faded(ringed ? tint : Theme.dusk, 0.5),
            tint: tint,
            lampX: lampX,
            lampY: lampY,
            reach: reach,
            wash: wash,
            ring: ringed ? 1 : 0
        });
    }
}
