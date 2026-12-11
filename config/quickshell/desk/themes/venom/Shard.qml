import QtQuick
import "Shards.js" as Shards

// A small cut stone in four facets, in the tones of `family`. Only a large one has joints
// between its facets, which would blur a small one.
Canvas {
    id: root

    property string family: "teal"

    implicitWidth: 12
    implicitHeight: 16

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
        Shards.gem(ctx, width, height, Theme.families[family], width >= 16 ? Theme.joint : null);
    }
}
