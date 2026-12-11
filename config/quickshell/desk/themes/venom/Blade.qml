import QtQuick
import "Shards.js" as Shards

// The long facet that holds the chosen row of a list, pointed at both ends, in the tones of
// `family`.
Canvas {
    id: root

    property string family: "red"

    onFamilyChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    Connections {
        target: Theme
        function onPaletteChanged() {
            root.requestPaint();
        }
    }

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        Shards.blade(ctx, width, height, Theme.families[family], Theme.joint);
    }
}
