import QtQuick
import qs.services.launcher

// The launcher: a great jellyfish that unfurls. As `shown` goes from 0 to 1 its bell appears and
// swells at the top, its tentacles trail down both sides, and the housing that holds the matches
// fills in between them from under the bell, while an astronaut drifts up to it; motes of light
// escape from the sides at the end. It folds up the same way backwards.
Item {
    id: jelly
    width: 720
    height: Launcher.hasList ? 736 : 336 + list.messageRoom

    // How dark the screen goes behind the launcher.
    readonly property real backdrop: 0.4
    readonly property int rowHeight: 44

    readonly property int openDuration: 480
    readonly property int closeDuration: 240

    // How far the jellyfish has unfurled: 0 nothing, 1 in place.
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

    readonly property real swollen: settling(0, 0.3)
    // The bell swells a little past its size, then settles.
    readonly property real throb: Math.sin(Math.PI * during(0.3, 0.6))
    readonly property real trailed: settling(0.18, 0.86)
    readonly property real filled: settling(0.26, 0.95)
    readonly property real drifted: settling(0.3, 1)

    // The housing stands `inset` in from the sides, its top under the rim of the bell, `rim`
    // down from the top; the tentacles trail `tail` below it.
    readonly property int inset: 70
    readonly property int rim: 152
    readonly property int tail: 40
    readonly property int overhang: 22

    Item {
        id: body
        x: jelly.inset
        y: jelly.rim - 8
        width: parent.width - 2 * x
        height: housing.height * jelly.filled
        clip: true

        Casing {
            id: housing
            width: parent.width
            height: jelly.height - jelly.tail - body.y
            cut: 14
            hatches: 7
            gap: 6
        }

        // The shadow of the bell on the top of the housing.
        Shading {
            x: 1
            y: 9
            width: parent.width - 2
            height: 16
        }

        LauncherList {
            id: list
            x: 26
            y: 38
            width: parent.width - 2 * x
            height: housing.height - y - 12
            rowHeight: jelly.rowHeight
        }
    }

    Item {
        id: trail
        y: jelly.rim - 4
        width: parent.width
        height: (parent.height - y) * jelly.trailed
        clip: true

        Repeater {
            model: 2

            Tentacles {
                required property int index
                mirrored: index === 1
                x: mirrored ? jelly.width - jelly.inset + edge - width : jelly.inset - edge
                width: 64
                height: jelly.height - trail.y
            }
        }
    }

    // The astronaut drifts in from the right and stops by the tentacles.
    Astronaut {
        x: jelly.width - 26 + 46 * (1 - jelly.drifted)
        y: jelly.height * 0.56 + 26 * (1 - jelly.drifted)
        rotation: 24 - 12 * jelly.drifted
        opacity: jelly.during(0.3, 0.55)
    }

    Sparks {
        x: jelly.inset
        y: body.y
        width: body.width
        height: jelly.height - y
        spent: Launcher.open ? jelly.during(0.78, 1) : 0
    }

    JellyBell {
        id: bell
        x: jelly.inset - jelly.overhang - margin
        y: jelly.rim - height + dip
        width: jelly.width - 2 * x
        height: jelly.rim + dip - 2
        transformOrigin: Item.Bottom
        scale: 0.3 + 0.7 * jelly.swollen + 0.035 * jelly.throb
        opacity: jelly.during(0, 0.14)
    }

    // What is asked, on the name tag pinned over the rim of the bell.
    NamePlate {
        anchors.horizontalCenter: parent.horizontalCenter
        y: jelly.rim - height / 2 + 2
        text: Launcher.menu ? Launcher.menu.prompt : "Applications"
        opacity: jelly.during(0.12, 0.3)
    }
}
