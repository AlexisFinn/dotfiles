import QtQuick
import "Neon.js" as Neon

// Wet paving under a sign: dark pools, and what they reflect of the sign in strokes of its
// colours, which show as much as `glow`, the light the sign gives from 0 to 1.
Item {
    id: puddle

    property real glow: 1

    Canvas {
        id: pools
        anchors.fill: parent

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            Neon.pools(ctx, width, height);
        }
    }

    Canvas {
        id: mirror
        anchors.fill: parent
        visible: puddle.glow > 0
        opacity: puddle.glow

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            Neon.reflection(ctx, width, height, [[0.5, 0.26, Theme.ember], [0.56, 0.08, Theme.amber], [0.72, 0.07, Theme.cyan], [0.2, 0.07, Theme.ember]]);
        }
    }

    Connections {
        target: Theme
        function onPaletteChanged() {
            pools.requestPaint();
            mirror.requestPaint();
        }
    }
}
