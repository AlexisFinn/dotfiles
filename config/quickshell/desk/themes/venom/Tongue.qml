import QtQuick
import "Shards.js" as Shards

// The tongue, in red facets from blood to salmon. Its root stands at (`rootX`, `rootY`) of the
// item; `out` goes from 0, drawn back into the mouth, to 1, hanging out and curled up at its
// tip.
Canvas {
    id: root

    property real out: 1

    readonly property real rootX: Shards.tongueReach.left
    readonly property real rootY: Shards.tongueReach.above

    width: Shards.tongueReach.left + Shards.tongueReach.right
    height: Shards.tongueReach.above + Shards.tongueReach.below
    visible: out > 0

    transform: [
        Scale {
            origin.x: root.rootX
            origin.y: root.rootY
            xScale: 0.12 + 0.88 * root.out
            yScale: xScale
        },
        Rotation {
            origin.x: root.rootX
            origin.y: root.rootY
            angle: -75 * (1 - root.out)
        }
    ]

    Connections {
        target: Theme
        function onPaletteChanged() {
            root.requestPaint();
        }
    }

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        Shards.tongue(ctx, rootX, rootY, 4, [Theme.salmon, Theme.salmon, Theme.coral, Theme.coral, Theme.red], [Theme.red, Theme.redDeep, Theme.redDeep, Theme.blood], [Theme.blood, Theme.redDeep], Theme.joint);
    }
}
