import QtQuick
import "Torii.js" as Torii

// A shrine gate as tall as the bar, snow on its lintel, with its content on a dark pane
// between the posts.
Item {
    id: root

    default property alias content: row.data

    // How far the lintel reaches past each post, and how wide a post is.
    readonly property int overhang: 20
    readonly property int post: 6
    property int padding: 12

    readonly property real lintelTop: 3
    readonly property real sag: 3.2
    readonly property real lintel: 5
    readonly property real tie: 9.5
    readonly property real tieDepth: 2.5

    implicitWidth: row.implicitWidth + 2 * (overhang + post + padding)
    implicitHeight: Theme.barHeight

    Rectangle {
        x: root.overhang + 2
        y: root.lintelTop + root.sag + 2
        width: parent.width - 2 * x
        height: parent.height - y
        color: Theme.panel
    }

    Canvas {
        id: frame
        anchors.fill: parent

        onWidthChanged: requestPaint()

        Connections {
            target: Theme
            function onPaletteChanged() {
                frame.requestPaint();
            }
        }

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            Torii.gate(ctx, 0, root.lintelTop, width, height - root.lintelTop, {
                sag: root.sag,
                lintel: root.lintel,
                slant: 3,
                inset: root.overhang,
                post: root.post,
                lean: 1.5,
                tie: root.tie,
                tieDepth: root.tieDepth,
                tieOut: 8,
                timber: Theme.iceShade,
                light: Theme.iceDeep,
                deep: Theme.timber
            });
            Torii.snowOn(ctx, 1, width - 1, Torii.lintelEdge(0, width, root.lintelTop, root.sag), 3.4, 3, Theme.snow, Theme.snowShade);
        }
    }

    Row {
        id: row
        readonly property real head: root.lintelTop + root.tie + root.tieDepth
        x: root.overhang + root.post + root.padding
        y: head
        height: parent.height - head - 1
        spacing: 10
    }
}
