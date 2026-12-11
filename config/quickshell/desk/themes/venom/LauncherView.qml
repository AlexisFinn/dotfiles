import QtQuick
import qs.services.launcher

// The launcher: the head of the creature seen from the front, and the list in its mouth.
// As `shown` goes from 0 to 1 the head appears with its jaws shut in the middle of the screen,
// white teeth meshed; the jaws part, the upper one rising with the skull and the lower one
// sinking, and uncover the list in the black of the mouth. The eyes then open, and the tongue
// lashes out over the lower teeth to hang at the side. It all goes the same way backwards.
Item {
    id: stage
    width: 760
    height: crown + upper.gum + gape + lower.gum + tail

    // How dark the screen goes behind the launcher.
    readonly property real backdrop: 0.55
    readonly property int rowHeight: 44

    readonly property int openDuration: 500
    readonly property int closeDuration: 260

    // How far the mouth has opened: 0 gone, 1 wide open with the tongue out.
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

    // The skull stands `crown` tall above the upper gum, and the tongue hangs `tail` under
    // the lower one; the two are about equal, which keeps the mouth in the middle.
    readonly property int crown: 108
    readonly property int tail: 102
    // The teeth reach `bite` into the mouth from each gum; what is written keeps clear of them.
    readonly property int bite: upper.reach
    readonly property int lip: bite + 8
    readonly property int margin: 30
    // The room of the field, nine rows and the keys.
    readonly property int list: 476

    // How far apart the gums are with the mouth wide open, and at this instant. Shut, the
    // teeth of one jaw reach the gum of the other.
    readonly property real gape: 2 * lip + (Launcher.hasList ? list : 76 + maw.messageRoom)
    readonly property real gap: bite + (gape - bite) * settling(0.04, 0.55)
    readonly property real upperLine: crown + upper.gum + (gape - gap) / 2
    readonly property real lowerLine: upperLine + gap

    opacity: during(0, 0.07)

    // The inside of the mouth, uncovered between the two gums.
    Item {
        y: stage.upperLine
        width: parent.width
        height: stage.gap
        clip: true

        Rectangle {
            anchors.fill: parent
            color: Theme.ink
        }

        Item {
            y: stage.crown + upper.gum - stage.upperLine
            width: parent.width
            height: stage.gape

            Cheeks {
                width: parent.width
                height: 2 * stage.lip + stage.list
            }

            Maw {
                id: maw
                x: stage.margin
                y: stage.lip
                width: parent.width - 2 * stage.margin
                height: parent.height - 2 * stage.lip
                rowHeight: stage.rowHeight
            }
        }
    }

    Skull {
        y: upper.y - height
        width: parent.width
        height: stage.crown
        title: Launcher.menu ? Launcher.menu.prompt : "Applications"
        eyesOpen: stage.settling(0.42, 0.7)
        titleShown: stage.during(0.3, 0.5)
    }

    Jaw {
        id: upper
        y: stage.upperLine - gum
        width: parent.width
    }

    Jaw {
        id: lower
        y: stage.lowerLine - reach
        width: parent.width
        lower: true
        gum: 26
    }

    Tongue {
        x: parent.width - 150 - rootX
        y: stage.lowerLine - 2 - rootY
        out: stage.settling(0.5, 1)
    }
}
