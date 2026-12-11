import QtQuick
import "Shards.js" as Shards

// A gauge as a band of triangular facets under its name and its reading: one more facet
// fills for each `count`th of `fraction`. From `alertAbove` the filled facets and the reading
// turn red.
Item {
    id: root

    property string label
    property string value
    property real fraction: 0
    property real alertAbove: 0.85
    property int count: 10
    property int facet: 13
    property string family: "teal"

    readonly property bool alerting: fraction >= alertAbove
    // How many facets are filled: a whole number, so that nothing changes between two steps.
    readonly property int load: Math.round(Math.min(Math.max(fraction, 0), 1) * count)

    implicitWidth: band.width
    implicitHeight: Theme.panelHeight

    Text {
        y: 4
        text: root.label
        font.family: Theme.textFont
        font.pixelSize: 11
        color: Theme.textDim
    }

    Text {
        anchors.right: parent.right
        y: 3
        text: root.value
        font.family: Theme.textFont
        font.pixelSize: 12
        font.weight: Font.DemiBold
        color: root.alerting ? Theme.salmon : Theme.text
    }

    Canvas {
        id: band
        y: parent.height - height - 4
        width: (root.count - 1) * (root.facet / 2 + 1) + root.facet
        height: 6

        Connections {
            target: root
            function onLoadChanged() {
                band.requestPaint();
            }
            function onAlertingChanged() {
                band.requestPaint();
            }
        }

        Connections {
            target: Theme
            function onPaletteChanged() {
                band.requestPaint();
            }
        }

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            const lit = Theme.families[root.alerting ? "red" : root.family];
            Shards.tally(ctx, root.count, root.facet, height, root.load, [lit[1], lit[0]], [Theme.petrol, Theme.tealDeep]);
        }
    }
}
