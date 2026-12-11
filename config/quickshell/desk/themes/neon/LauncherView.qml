import QtQuick
import qs.services.launcher

// The launcher: a large sign over the wet paving of the alley, with a cat sitting under it.
// The sign comes on as `shown` goes from 0 to 1: its dead casing drops on its two cables and
// pulls them taut, then its tubes strike one after the other, each in a few dry blinks: the
// title, then the frame and the column of signs, then the list. The paving reflects as much
// light as the sign gives, and the cat catches it on its fur. It goes out the same way
// backwards.
Item {
    id: stage
    width: 760
    height: Launcher.hasList ? 800 : 350 + board.messageRoom

    // How dark the screen goes behind the launcher.
    readonly property real backdrop: 0.45
    readonly property int rowHeight: 44

    readonly property int openDuration: 500
    readonly property int closeDuration: 260

    // How far the sign has come on: 0 gone, 1 hanging and lit.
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

    // The current in a tube that strikes while the clock goes from `from` to `to`: it catches,
    // fails and catches again in steps, and holds from `to` on.
    function striking(from: real, to: real): real {
        const t = during(from, to);
        return t <= 0 ? 0 : t < 0.16 ? 0.85 : t < 0.34 ? 0.08 : t < 0.46 ? 1 : t < 0.6 ? 0.2 : t < 0.74 ? 0.9 : t < 0.84 ? 0.45 : 1;
    }

    readonly property real dropped: settling(0, 0.3)
    // The cables give a little under the weight, then pull the casing back up.
    readonly property real give: Math.sin(Math.PI * during(0.3, 0.48))
    readonly property real titleLit: striking(0.24, 0.5)
    readonly property real rimLit: striking(0.42, 0.72)
    readonly property real listLit: striking(0.6, 0.94)
    // The light the whole sign gives, from 0 to 1.
    readonly property real glow: 0.25 * titleLit + 0.4 * rimLit + 0.35 * listLit

    // The casing hangs `signTop` under the top of the launcher, and the paving shows for
    // `ground` under it. The cables go up `rise` above it, out of any screen.
    readonly property int signTop: 22
    readonly property int ground: 112
    readonly property int fall: 340
    readonly property int rise: 1500
    // How far the paving and the cat spill out of the launcher on each side.
    readonly property int bleed: 60

    Puddle {
        x: -stage.bleed
        y: parent.height - stage.ground + 12
        width: parent.width + 2 * stage.bleed
        height: stage.ground - 12
        opacity: stage.during(0, 0.2)
        glow: stage.glow
    }

    Item {
        id: rig
        y: -(1 - stage.dropped) * stage.fall + 7 * stage.give
        width: parent.width
        height: parent.height
        opacity: stage.during(0, 0.1)

        Repeater {
            model: 2

            Rectangle {
                required property int index
                x: index === 0 ? sign.x + 110 : sign.x + sign.width - 110 - width
                y: -stage.rise
                width: 2.5
                height: stage.rise + stage.signTop - 6
                color: Theme.cable

                // The shackle that holds the casing.
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: parent.height - 2
                    width: 12
                    height: 9
                    radius: 2
                    color: Theme.metalDeep
                    border.width: 1
                    border.color: Theme.metalLight
                }
            }
        }

        Casing {
            id: sign
            x: 60
            y: stage.signTop
            width: parent.width - 2 * x
            height: parent.height - stage.signTop - stage.ground
            radius: 6

            Patina {
                anchors.fill: parent
                seed: 3
            }

            TubeFrame {
                anchors.fill: parent
                anchors.margins: 7
                radius: 8
                girth: 2.5
                lit: stage.rimLit
            }

            // A column of signs down the left of the casing, as on the large signs of the alley.
            Column {
                id: column
                x: 28
                anchors.verticalCenter: parent.verticalCenter
                spacing: (sign.height - 64 - count * 62) / Math.max(1, count - 1)

                readonly property int count: Math.max(1, Math.min(6, Math.floor((sign.height - 40) / 88)))

                Repeater {
                    model: column.count

                    Glyph {
                        required property int index
                        which: index
                        lit: stage.rimLit
                    }
                }
            }

            Rectangle {
                x: 100
                y: 20
                width: 1
                height: parent.height - 40
                color: Theme.faded(Theme.metalLight, 0.5)
            }

            // What is asked, on the plate at the head of the sign.
            TitlePlate {
                x: board.x + (board.width - width) / 2
                y: 22
                maxWidth: board.width - 60
                text: Launcher.menu ? Launcher.menu.prompt : "Applications"
                lit: stage.titleLit
            }

            SignBoard {
                id: board
                x: 120
                y: 78
                width: parent.width - x - 26
                height: parent.height - y - 20
                rowHeight: stage.rowHeight
                fieldLit: stage.rimLit
                lit: stage.listLit
            }
        }
    }

    Cat {
        x: -stage.bleed + 86 - feetX
        y: parent.height - feetY - 11
        opacity: stage.during(0, 0.2)
        glow: stage.glow
    }
}
