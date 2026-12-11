import QtQuick
import "Shards.js" as Shards

// A black plate of whatever size it is given, its four corners cut and filled with facets.
// The facets take the tones of `family`; one corner in four is lit in the brighter tones of
// `spark`.
Canvas {
    id: root

    property int cut: 9
    property int seed: 1
    property string family: "dead"
    property string spark: "teal"
    property color edge: Theme.tealDeep

    // The corners are cut unevenly, the first and the third deeper.
    readonly property var cuts: [cut, Math.round(cut * 0.6), Math.round(cut * 1.3), Math.round(cut * 0.75)]

    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    onFamilyChanged: requestPaint()
    onSparkChanged: requestPaint()
    onEdgeChanged: requestPaint()

    Connections {
        target: Theme
        function onPaletteChanged() {
            root.requestPaint();
        }
    }

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        Shards.plate(ctx, width, height, cuts, seed, Theme.ink, edge, Theme.families[family], Theme.families[spark], seed % 4, Theme.joint);
    }
}
