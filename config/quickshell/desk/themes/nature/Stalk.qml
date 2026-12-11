import QtQuick
import "Vine.js" as Vine

// A flower stalk: a stem that rises from a bottom corner of its box and bends over to the
// opposite top corner, two small leaves on its way, and a flower at its end. `side` is 1 for a
// stalk that bends to the right, -1 to the left; `bloom` is how open the flower is, from 0 to 1.
Item {
    id: root

    property int side: 1
    property real radius: 36
    property real bloom: 1

    transformOrigin: side > 0 ? Item.BottomLeft : Item.BottomRight

    Canvas {
        id: stem
        anchors.fill: parent

        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()

        Connections {
            target: Theme
            function onPaletteChanged() {
                stem.requestPaint();
            }
        }

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            const fromX = root.side > 0 ? 3 : width - 3;
            const toX = flower.x + flower.width / 2, toY = flower.y + flower.height / 2;
            const bendY = height * 0.3;
            const trace = () => {
                ctx.beginPath();
                ctx.moveTo(fromX, height);
                ctx.quadraticCurveTo(fromX, bendY, toX, toY);
            };
            ctx.lineCap = "round";
            trace();
            ctx.lineWidth = 6;
            ctx.strokeStyle = Theme.ink;
            ctx.stroke();
            trace();
            ctx.lineWidth = 3.4;
            ctx.strokeStyle = Theme.leafDeep;
            ctx.stroke();

            // The leaves stand on the outside of the bend.
            const marks = [0.42, 0.68];
            for (let index = 0; index < marks.length; index++) {
                const t = marks[index], r = 1 - t;
                const x = r * r * fromX + 2 * r * t * fromX + t * t * toX;
                const y = r * r * height + 2 * r * t * bendY + t * t * toY;
                const angle = -Math.PI / 2 + root.side * (index ? -0.5 : 1.25);
                Vine.leaf(ctx, x, y, angle, 46 - 10 * index, 5, root.side * 4, Theme.leaf, Theme.leafDeep, Theme.stem);
            }
        }
    }

    Bloom {
        id: flower
        x: root.side > 0 ? parent.width - width : 0
        radius: root.radius
        turn: root.side * 0.5
        visible: scale > 0
        scale: root.bloom
    }
}
