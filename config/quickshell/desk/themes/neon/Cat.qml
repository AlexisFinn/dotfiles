import QtQuick
import "Alleycat.js" as Alleycat

// A cat sitting with its back to the screen, under a sign on its right: a dark shape, whose
// fur warms and whose head and right side catch the light of the sign as `glow` goes from 0 to
// 1. Its feet stand at (`feetX`, `feetY`).
Item {
    id: cat

    property real glow: 1
    property real size: 1.7

    width: 52 * size
    height: 68 * size

    readonly property real feetX: 36 * size
    readonly property real feetY: height - 1

    readonly property color dark: Qt.rgba(0.06, 0.045, 0.04, 1)

    Canvas {
        anchors.fill: parent

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            Alleycat.cat(ctx, cat.feetX, cat.feetY, cat.size, cat.dark);
        }
    }

    Canvas {
        anchors.fill: parent
        visible: cat.glow > 0
        opacity: cat.glow

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            Alleycat.cat(ctx, cat.feetX, cat.feetY, cat.size, Qt.tint(cat.dark, Theme.faded(Theme.ember, 0.16)));
            Alleycat.rim(ctx, cat.feetX, cat.feetY, cat.size, Theme.faded(Theme.ember, 0.85));
        }
    }
}
