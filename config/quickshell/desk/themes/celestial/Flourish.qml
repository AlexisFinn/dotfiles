import QtQuick
import "Sky.js" as Sky

// The flourish under a name on the chart.
Canvas {
    id: root

    property color tone: Theme.faded(Theme.gold, 0.8)

    implicitWidth: 64
    implicitHeight: 10

    onToneChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        Sky.flourish(ctx, width, height, tone);
    }
}
