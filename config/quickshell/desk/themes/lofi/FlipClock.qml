import QtQuick
import "Lofi.js" as Lofi

// The time as on a flip clock: tall rounded digits on a dark screen, each cut across its middle
// by the hinge of its two flaps, the lower flap a shade dimmer. `time` is "HH:mm".
Rectangle {
    id: root

    property string time: "00:00"

    readonly property real digitWidth: 12.5
    readonly property real weight: 3.3
    readonly property real digitHeight: 2 * digitWidth - weight
    readonly property real gap: 4
    readonly property real colonWidth: 10

    implicitWidth: 4 * digitWidth + 2 * gap + colonWidth + 20
    implicitHeight: 30
    radius: 6
    color: Theme.screen
    border.width: 1
    border.color: Theme.faded(Theme.duskDeep, 0.55)

    Canvas {
        id: face
        anchors.fill: parent

        property string time: root.time
        onTimeChanged: requestPaint()

        Connections {
            target: Theme
            function onPaletteChanged() {
                face.requestPaint();
            }
        }

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            const top = (height - root.digitHeight) / 2;
            const middle = height / 2;
            const dim = Qt.darker(Theme.text, 1.28);
            // Each flap is drawn through its own half of the face, a hairline apart.
            for (const [from, to, color] of [[0, middle - 0.6, Theme.text], [middle + 0.6, height, dim]]) {
                ctx.save();
                ctx.beginPath();
                ctx.rect(0, from, width, to - from);
                ctx.clip();
                let x = 10;
                for (const symbol of root.time) {
                    if (symbol === ":") {
                        for (const y of [middle - 5, middle + 5]) {
                            ctx.beginPath();
                            ctx.arc(x + root.colonWidth / 2 - root.gap / 2, y, 1.7, 0, 2 * Math.PI);
                            ctx.fillStyle = color;
                            ctx.fill();
                        }
                        x += root.colonWidth;
                    } else {
                        Lofi.strokeDigit(ctx, symbol, x, top, root.digitWidth, root.weight, color);
                        x += root.digitWidth + root.gap;
                    }
                }
                ctx.restore();
            }
        }
    }
}
