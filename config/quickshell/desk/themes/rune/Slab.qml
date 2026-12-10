import QtQuick
import "Rune.js" as Rune

// A long slab of dark stone, cracked and cushioned with moss along its top. `seed` shapes it.
Item {
    id: root

    default property alias content: row.data
    property int padding: 14
    property real seed: 1

    implicitWidth: row.implicitWidth + 2 * padding
    implicitHeight: Theme.panelHeight

    Canvas {
        id: face
        readonly property int pad: 9
        x: -pad
        y: -pad
        width: parent.width + 2 * pad
        height: parent.height + 2 * pad

        onWidthChanged: requestPaint()

        Connections {
            target: Theme
            function onPaletteChanged() {
                face.requestPaint();
            }
        }

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            const wide = root.width;
            const tall = root.height;
            const trace = () => Rune.stone(ctx, pad, pad, wide, tall, root.seed);
            ctx.globalAlpha = 0.3;
            ctx.save();
            ctx.translate(1.5, 2.5);
            trace();
            ctx.fillStyle = "black";
            ctx.fill();
            ctx.restore();
            ctx.globalAlpha = 0.93;
            Rune.hewn(ctx, trace, Theme.stoneTones, 1.6);
            ctx.globalAlpha = 1;
            ctx.save();
            trace();
            ctx.clip();
            const at = pad + wide * (0.36 + 0.2 * Rune.noise(root.seed));
            Rune.crack(ctx, [[at, pad], [at + 4, pad + 7], [at + 1, pad + 12], [at + 7, pad + 19]], Theme.stoneTones);
            Rune.crack(ctx, [[pad + wide - 9, pad + tall], [pad + wide - 15, pad + tall - 8], [pad + wide - 12, pad + tall - 13]], Theme.stoneTones);
            ctx.restore();
            const top = () => pad + 0.6;
            Rune.moss(ctx, Rune.along(pad + wide * 0.05, pad + wide * 0.05 + Math.min(70, wide * 0.24), top), 4.6, root.seed, Theme.mossTones, 5);
            Rune.moss(ctx, Rune.along(pad + wide * 0.62, pad + wide * 0.62 + Math.min(46, wide * 0.16), top), 3.6, root.seed + 7, Theme.mossTones, 4);
        }
    }

    Row {
        id: row
        anchors.centerIn: parent
        height: parent.height
        spacing: 10
    }
}
