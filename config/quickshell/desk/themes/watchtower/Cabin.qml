import QtQuick

// A lookout cabin of whatever size it is given: a wall under a pagoda roof, with `title` on the
// board that runs under the eaves and a strip of ranges and pines along its foot. `bodyTop` is
// where the wall is free below the board, `inset` how far it stands in from the sides.
Item {
    id: root

    property string title
    property real seed: 1
    property int country: 26

    readonly property int inset: 16
    readonly property int spire: 12
    readonly property int roofHeight: 42
    readonly property int fascia: 26
    readonly property int bodyTop: spire + roofHeight + fascia

    Board {
        x: root.inset
        y: root.spire + root.roofHeight - 2
        width: parent.width - 2 * root.inset
        height: parent.height - y
        radius: 0
        seed: root.seed
        country: root.country
    }

    Rectangle {
        x: root.inset - 5
        y: root.spire + root.roofHeight - 2
        width: parent.width - 2 * x
        height: root.fascia
        color: Theme.night

        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 1
            text: root.title
            font.family: Theme.labelFont
            font.pixelSize: 12
            font.weight: Font.Bold
            font.capitalization: Font.AllUppercase
            font.letterSpacing: 3.5
            color: Theme.glowPale
        }
    }

    Roof {
        width: parent.width
        height: root.roofHeight + root.spire
        spire: root.spire
        lift: 4
        light: Theme.rim
    }
}
