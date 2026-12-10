import QtQuick
import "Torii.js" as Torii

// A dark board of whatever size it is given, with snow lying along its top, which rises `rise`
// above it. `seed` shapes the drift and `depth` is how thick it lies.
Item {
    id: root

    property real seed: 1
    property real depth: 4.6
    property color tone: Theme.panel
    property color rim: Theme.faded(Theme.iceDeep, 0.4)

    readonly property int rise: Math.ceil(depth) + 3

    Rectangle {
        x: 1
        y: 2
        width: parent.width
        height: parent.height
        radius: 4
        color: "black"
        opacity: 0.3
    }

    Rectangle {
        anchors.fill: parent
        radius: 4
        color: root.tone
        border.width: 1
        border.color: root.rim
    }

    // The end grain: a hairline a little way in from each end of the board.
    Repeater {
        model: [6, root.width - 7]

        Rectangle {
            required property real modelData
            x: modelData
            y: 4
            width: 1
            height: root.height - 8
            color: Theme.faded(Theme.iceDeep, 0.22)
        }
    }

    Canvas {
        id: snow
        x: -2
        y: -root.rise
        width: parent.width + 4
        height: root.rise + 3

        onWidthChanged: requestPaint()

        Connections {
            target: Theme
            function onPaletteChanged() {
                snow.requestPaint();
            }
        }

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            Torii.snowOn(ctx, 3, width - 3, () => root.rise + 0.6, root.depth, root.seed, Theme.snow, Theme.snowShade);
        }
    }
}
