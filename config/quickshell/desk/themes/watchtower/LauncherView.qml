import QtQuick
import qs.services.launcher
import "Watch.js" as Watch

// The launcher: a fire lookout, with the matches behind the windows of its cabin. The tower
// goes up as `shown` goes from 0 to 1: it rises on its trestle out of the wood, the pines of
// the foreground grow up at its feet, then the lamps go on in the cabin, the search field
// first and the rows one after the other, while the moon comes up behind the roof and smoke
// curls out of the stovepipe. It comes down the same way backwards.
Item {
    id: tower
    width: 720
    height: wallTop + fascia + 12 + (Launcher.hasList ? 406 : 44 + windows.messageRoom) + 8 + railing + deck + stilts

    // How dark the screen goes behind the launcher.
    readonly property real backdrop: 0.35
    readonly property int rowHeight: 44

    readonly property int openDuration: 500
    readonly property int closeDuration: 260

    // How far the tower has gone up: 0 out of sight, 1 standing with its lamps on.
    property real shown: 1

    // `shown` slows down as it nears 1; this is the time gone by, from 0 to 1 at an even pace.
    readonly property real clock: 1 - Math.pow(1 - shown, 1 / 3)

    // How far a part has come, when it moves while the clock goes from `from` to `to`.
    function during(from: real, to: real): real {
        return Math.max(0, Math.min(1, (clock - from) / (to - from)));
    }

    // The same, for a part that slows down as it arrives.
    function settling(from: real, to: real): real {
        return 1 - Math.pow(1 - during(from, to), 3);
    }

    readonly property real raised: settling(0, 0.4)
    readonly property real grown: settling(0.16, 0.62)
    readonly property real fieldLit: during(0.3, 0.44)
    readonly property real rowsLit: during(0.42, 0.9)
    readonly property real moonrise: settling(0.32, 1)
    readonly property real smoking: settling(0.55, 1)

    // The tower, from the top: the sky left above the peak, the roof, the wall of the cabin
    // `inset` in from the sides with the `fascia` board under the eaves, the `railing` and the
    // `deck` of the gallery, and the trestle, `stilts` tall.
    readonly property int headroom: 46
    readonly property int roofHeight: 96
    readonly property int inset: 40
    readonly property int fascia: 28
    readonly property int railing: 20
    readonly property int deck: 24
    readonly property int stilts: 130
    readonly property int wallTop: headroom + roofHeight
    readonly property int deckTop: height - stilts - deck

    // How far the pines of the foreground stand out of the launcher on each side.
    readonly property int bleed: 190

    // The moon comes up from behind the cabin.
    Rectangle {
        x: 500
        y: tower.wallTop + 40 - (tower.wallTop + 36) * tower.moonrise
        width: 68
        height: 68
        radius: 34
        visible: tower.moonrise > 0
        color: Theme.moon
    }

    Item {
        id: lookout
        y: (1 - tower.raised) * tower.height
        width: parent.width
        height: parent.height

        Smoke {
            x: stovepipe.x - 12
            y: stovepipe.y - height + 2
            width: 34
            height: 52
            transformOrigin: Item.Bottom
            scale: tower.smoking
            visible: tower.smoking > 0
        }

        Rectangle {
            id: stovepipe
            x: 196
            y: tower.headroom + 22
            width: 10
            height: 44
            color: Theme.night

            Rectangle {
                x: -2
                width: parent.width + 4
                height: 4
                color: Theme.night
            }
        }

        Canvas {
            id: trestle
            y: parent.height - tower.stilts
            width: parent.width
            height: tower.stilts

            Connections {
                target: Theme
                function onPaletteChanged() {
                    trestle.requestPaint();
                }
            }

            onPaint: {
                const ctx = getContext("2d");
                ctx.reset();
                Watch.trestle(ctx, 70, 0, width - 140, width - 50, height, 5, 2, 10, Theme.night);
            }
        }

        Rectangle {
            id: wall
            x: tower.inset
            y: tower.wallTop - 2
            width: parent.width - 2 * tower.inset
            height: tower.deckTop - y
            color: Theme.wall
        }

        // What is asked, on the board that runs under the eaves.
        Rectangle {
            x: tower.inset - 8
            y: tower.wallTop - 2
            width: parent.width - 2 * x
            height: tower.fascia + 2
            color: Theme.night

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 1
                width: Math.min(implicitWidth, 460)
                elide: Text.ElideRight
                text: Launcher.menu ? Launcher.menu.prompt : "Applications"
                font.family: Theme.labelFont
                font.pixelSize: 13
                font.weight: Font.Bold
                font.capitalization: Font.AllUppercase
                font.letterSpacing: 4
                color: Theme.glowPale
            }
        }

        Roof {
            x: -18
            y: tower.headroom - spire
            width: parent.width + 36
            height: tower.roofHeight + spire
            spire: 24
            lift: 9
            light: Theme.rim
        }

        CabinWindows {
            id: windows
            x: tower.inset + 22
            y: tower.wallTop + tower.fascia + 12
            width: parent.width - 2 * x
            height: tower.deckTop - tower.railing - 8 - y
            fieldLit: tower.fieldLit
            rowsLit: tower.rowsLit
            rowHeight: tower.rowHeight
        }

        // The gallery: a railing in front of the foot of the wall, on a deck that reaches
        // beyond it on both sides and bears the keys.
        Item {
            id: gallery
            x: 8
            y: tower.deckTop - tower.railing
            width: parent.width - 16
            height: tower.railing + tower.deck

            readonly property int posts: Math.floor(width / 22)

            Repeater {
                model: gallery.posts

                Rectangle {
                    required property int index
                    x: Math.round(index * (gallery.width - width) / (gallery.posts - 1))
                    width: 4
                    height: tower.railing
                    color: Theme.night
                }
            }

            Rectangle {
                width: parent.width
                height: 5
                color: Theme.night

                Rectangle {
                    width: parent.width
                    height: 1
                    color: Theme.rim
                }
            }

            Rectangle {
                y: tower.railing
                width: parent.width
                height: tower.deck
                color: Theme.night

                Text {
                    anchors.centerIn: parent
                    opacity: tower.fieldLit
                    text: (Launcher.hasList ? "Entrée  choisir   ·   Tab  suivant" : "Entrée  valider") + "   ·   Échap  fermer"
                    font.family: Theme.labelFont
                    font.pixelSize: 10
                    font.weight: Font.Medium
                    font.letterSpacing: 0.8
                    color: Theme.textDim
                }
            }
        }
    }

    // The pines of the foreground grow up in front of the feet of the trestle.
    Canvas {
        id: pines
        x: -tower.bleed
        y: parent.height - height * tower.grown
        width: parent.width + 2 * tower.bleed
        height: 290

        Connections {
            target: Theme
            function onPaletteChanged() {
                pines.requestPaint();
            }
        }

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            // Each pine: how far out of the side of the launcher it stands, and how tall. The
            // same pines stand on both sides, a little shorter on the right.
            const stand = [[-112, 150], [-58, 262], [-8, 96], [26, 58], [70, 34]];
            ctx.beginPath();
            for (let index = 0; index < stand.length; index++) {
                const out = stand[index][0];
                const tall = stand[index][1];
                Watch.pinePath(ctx, tower.bleed + out, height + 4, tall, tall * 0.2);
                Watch.pinePath(ctx, width - tower.bleed - out, height + 4, tall * 0.92, tall * 0.19);
            }
            ctx.fillStyle = Theme.night;
            ctx.fill();
        }
    }
}
