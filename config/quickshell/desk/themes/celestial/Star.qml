import QtQuick
import "Sky.js" as Sky

// A five-pointed star as large as it is given, turned by `turn` radians. A `bright` one shines:
// smaller in its square, in a halo, with four fine rays.
Canvas {
    id: root

    property color tone: Theme.gold
    property real turn: 0
    property bool bright: false

    implicitWidth: 12
    implicitHeight: width

    onToneChanged: requestPaint()
    onBrightChanged: requestPaint()
    onWidthChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        Sky.star(ctx, width, turn, tone, bright);
    }
}
