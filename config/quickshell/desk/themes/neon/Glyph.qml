import QtQuick
import "Neon.js" as Neon

// One invented sign bent out of neon tube. Without current it is grey glass; as `lit` goes to 1
// it takes its colour and its halo. `which` picks the sign.
Item {
    id: glyph

    property int which: 0
    property color color: Theme.ember
    property real lit: 1
    property real girth: 3

    // The halo spills this far around the strokes.
    readonly property real margin: girth * 3

    implicitWidth: 52
    implicitHeight: 62

    function trace(ctx) {
        Neon.traceGlyph(ctx, which, margin, margin, width, height);
    }

    Canvas {
        id: glass
        x: -glyph.margin
        y: -glyph.margin
        width: parent.width + 2 * glyph.margin
        height: parent.height + 2 * glyph.margin

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            Neon.deadTube(ctx, glyph.trace, glyph.girth, Theme.dead);
        }
    }

    Canvas {
        id: light
        x: -glyph.margin
        y: -glyph.margin
        width: parent.width + 2 * glyph.margin
        height: parent.height + 2 * glyph.margin
        visible: glyph.lit > 0
        opacity: glyph.lit

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            Neon.tube(ctx, glyph.trace, glyph.girth, glyph.color, Theme.hot(glyph.color));
        }
    }

    onColorChanged: light.requestPaint()

    Connections {
        target: Theme
        function onPaletteChanged() {
            glass.requestPaint();
        }
    }
}
