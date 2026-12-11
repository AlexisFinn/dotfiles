import QtQuick
import "Lofi.js" as Lofi

// A laptop seen from the front and a little above: the keyboard lying towards the eye and,
// standing behind it, the lid with a 16:10 screen in a thin bezel. What the laptop is given to
// show stands on that screen.
//
// `opened` runs from 0, the lid shut on the keyboard, to 1, the lid up. On the way the lid swings
// on its hinge, and the screen lights up at the end.
Item {
    id: laptop

    property int lidWidth: 832
    property real opened: 1
    default property alias content: screen.data

    readonly property int lidHeight: Math.round(lidWidth * 10 / 16)
    readonly property int bezel: 12

    // The eye looks down on the keyboard by `tilt` radians, from `eye` away.
    readonly property real tilt: 10 * Math.PI / 180
    readonly property real eye: 4800
    readonly property int lip: 10
    readonly property int shadow: 8

    // The keyboard is as deep as the lid is tall: this is where its front edge shows.
    readonly property var front: Lofi.ahead(lidHeight, tilt, eye)

    // How far the lid leans towards the eye from upright, in radians. Past a quarter turn it
    // shows its back.
    readonly property real lean: (1 - opened) * (Math.PI / 2 + tilt)
    readonly property bool faceDown: lean > Math.PI / 2

    // How bright the screen is, and with it whatever the laptop lights around itself.
    readonly property real lit: Math.max(0, Math.min(1, (opened - 0.6) / 0.4))

    implicitWidth: Math.ceil(lidWidth * front.scale) + 2
    implicitHeight: lidHeight + Math.ceil(front.drop) + lip + shadow

    Canvas {
        id: deck
        y: laptop.lidHeight
        width: parent.width
        height: parent.height - y

        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()

        Connections {
            target: Theme
            function onPaletteChanged() {
                deck.requestPaint();
            }
        }

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            Lofi.deck(ctx, width / 2, 0, {
                width: laptop.lidWidth,
                depth: laptop.lidHeight,
                tilt: laptop.tilt,
                eye: laptop.eye,
                lip: laptop.lip,
                shell: Theme.lidLight,
                edge: Theme.lid,
                well: Theme.screen,
                key: Theme.faded(Theme.dusk, 0.24),
                pad: Theme.faded(Theme.dusk, 0.13),
                light: Theme.dusk
            });
        }
    }

    // The lid. One pixel is left clear on either side, so that its slanted edges stay smooth
    // while it swings as a single picture.
    Item {
        id: lid
        x: (parent.width - width) / 2
        width: laptop.lidWidth + 2
        height: laptop.lidHeight

        layer.enabled: laptop.opened > 0 && laptop.opened < 1
        layer.smooth: true

        // A turn about the bottom edge that brings the top towards the eye, seen from `eye`
        // away: a point is divided by `1 + (y - height) * near`.
        transform: Matrix4x4 {
            readonly property real near: Math.sin(laptop.lean) / laptop.eye
            readonly property real upright: Math.cos(laptop.lean)
            readonly property real middle: lid.width / 2
            readonly property real hinge: lid.height

            matrix: Qt.matrix4x4(1, middle * near, 0, -middle * hinge * near, 0, upright + hinge * near, 0, hinge * (1 - hinge * near - upright), 0, 0, 1, 0, 0, near, 0, 1 - hinge * near)
        }

        Rectangle {
            id: shell
            anchors.fill: parent
            anchors.leftMargin: 1
            anchors.rightMargin: 1
            topLeftRadius: 16
            topRightRadius: 16
            bottomLeftRadius: 5
            bottomRightRadius: 5
            color: Theme.lid
            border.width: 1
            border.color: Theme.faded(Theme.dusk, 0.3)
        }

        // The back of the lid: a small round mark in its middle.
        Rectangle {
            anchors.centerIn: shell
            visible: laptop.faceDown
            width: 28
            height: 28
            radius: 14
            color: Theme.faded(Theme.dusk, 0.3)
        }

        Item {
            anchors.fill: shell
            visible: !laptop.faceDown

            // The camera, in the middle of the top bezel.
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                y: laptop.bezel / 2 - 1
                width: 3
                height: 3
                radius: 1.5
                color: Theme.faded(Theme.dusk, 0.45)
            }

            Rectangle {
                id: pane
                anchors.fill: parent
                anchors.margins: laptop.bezel
                radius: 8
                color: Theme.screen
            }

            Item {
                id: screen
                anchors.fill: pane
                opacity: laptop.lit
            }

            // The more the lid leans, the less light its face catches.
            Rectangle {
                anchors.fill: parent
                topLeftRadius: shell.topLeftRadius
                topRightRadius: shell.topRightRadius
                bottomLeftRadius: shell.bottomLeftRadius
                bottomRightRadius: shell.bottomRightRadius
                visible: opacity > 0
                color: "black"
                opacity: 0.55 * (1 - Math.cos(laptop.lean))
            }
        }
    }
}
