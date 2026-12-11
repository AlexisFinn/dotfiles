import QtQuick
import "Sky.js" as Sky

// A moon whose lit part grows from the right as `phase` goes from 0, a new moon, to 1, a full
// one. The phase moves by sixteenths, so that the moon is repainted only when it changes
// visibly.
Canvas {
    id: root

    property real phase: 0
    property color tone: Theme.goldPale

    readonly property real step: Math.round(Math.min(Math.max(phase, 0), 1) * 16) / 16

    implicitWidth: 20
    implicitHeight: 20

    onStepChanged: requestPaint()
    onToneChanged: requestPaint()

    Connections {
        target: Theme
        function onPaletteChanged() {
            root.requestPaint();
        }
    }

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        Sky.moon(ctx, width / 2, height / 2, width / 2 - 1, step, Theme.nightLight, tone, Theme.faded(tone, 0.75));
    }
}
