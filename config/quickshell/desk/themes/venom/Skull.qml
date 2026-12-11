import QtQuick
import "Shards.js" as Shards

// The top of the head above the upper jaw, seen from the front: a low dome of dark facets
// with two slanted turquoise eyes, and what is asked written on the brow between them.
// `eyesOpen` goes from 0, eyes shut, to 1.
Item {
    id: root

    property string title
    property real eyesOpen: 1
    property real titleShown: 1

    Canvas {
        id: dome
        anchors.fill: parent

        Connections {
            target: Theme
            function onPaletteChanged() {
                dome.requestPaint();
            }
        }

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            Shards.skull(ctx, width, height, 6, [Theme.petrolDeep, Theme.petrolDeep, Theme.petrol, Theme.petrol, Theme.tealDeep], Theme.tealMid, Theme.joint);
        }
    }

    Repeater {
        model: 2

        Canvas {
            id: eye

            required property int index

            x: index ? root.width - 92 - width : 92
            y: 34
            width: 226
            height: 62
            transform: Scale {
                origin.y: eye.height / 2
                yScale: root.eyesOpen
            }

            Connections {
                target: Theme
                function onPaletteChanged() {
                    eye.requestPaint();
                }
            }

            onPaint: {
                const ctx = getContext("2d");
                ctx.reset();
                Shards.eye(ctx, width, height, index === 1, [Theme.eye, Theme.teal, Theme.tealMid], Theme.eyePale, Theme.joint);
            }
        }
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 11
        width: Math.min(implicitWidth, 250)
        elide: Text.ElideRight
        opacity: root.titleShown
        text: root.title
        font.family: Theme.titleFont
        font.pixelSize: 13
        font.weight: Font.ExtraBold
        font.capitalization: Font.AllUppercase
        font.letterSpacing: 3
        color: Theme.bone
    }
}
