import QtQuick
import "Wave.js" as Wave

// A swell across the whole width, drawn once: crests of `rise` every `period`, each curling to
// the right, the first one `lead` from the left. `fills` are its tones from the foam down, laid
// `step` apart; `clawed` crests end in fingers of foam.
Canvas {
    id: root

    property real period: 240
    property real rise: 46
    property real lead: 0
    property var fills: [Theme.foam, Theme.indigo, Theme.blue, Theme.indigo]
    property var step: [10, 13]
    property bool clawed: true

    // The room kept above the crests for their ink line and their fingers.
    property int crown: 8

    onWidthChanged: requestPaint()
    onFillsChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        Wave.swell(ctx, width, height, {
            period,
            rise,
            top: crown,
            lead,
            fills,
            step,
            claws: clawed,
            ink: Theme.ink,
            foam: Theme.foam
        });
    }
}
