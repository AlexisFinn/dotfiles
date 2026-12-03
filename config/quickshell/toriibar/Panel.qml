import QtQuick
import "Torii.js" as Torii

// A dark translucent beam with snow lying along its top. `seed` shapes the drift.
Item {
    id: root

    default property alias content: row.data
    property int padding: 14
    property real seed: 1

    implicitWidth: row.implicitWidth + 2 * padding
    implicitHeight: Theme.panelHeight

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
        color: Theme.panel
        border.width: 1
        border.color: Theme.faded(Theme.iceDeep, 0.4)
    }

    // The end grain: a hairline a little way in from each end of the beam.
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
        y: -snow.rise
        width: parent.width + 4
        height: snow.rise + 3

        readonly property int rise: 8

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
            Torii.snowOn(ctx, 3, width - 3, () => rise + 0.6, 4.6, root.seed, Theme.snow, Theme.snowShade);
        }
    }

    Row {
        id: row
        anchors.centerIn: parent
        height: parent.height
        spacing: 10
    }
}
