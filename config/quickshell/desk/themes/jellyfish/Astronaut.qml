import QtQuick
import "Jelly.js" as Jelly

// A small astronaut seen from the front, in the flat slate of the suit inside a cream line.
Canvas {
    id: astronaut

    width: 76
    height: 98

    Connections {
        target: Theme
        function onPaletteChanged() {
            astronaut.requestPaint();
        }
    }

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        Jelly.astronaut(ctx, width / 2, 2, 1, {
            suit: Theme.suitLight,
            shade: Theme.suit,
            dark: Theme.hollow,
            line: Theme.cream,
            glints: [Theme.green, Theme.pink]
        });
    }
}
