import QtQuick
import qs.services.launcher

// The launcher: a sheet of the star chart laid over the graduated ring of a planisphere, with
// the cat curled up on its top edge. As `shown` goes from 0 to 1 the ring turns into place
// while a constellation is traced round the sheet, star after star, from the middle of its top
// edge down both sides; the sheet shows between the two lines as they come down. The cat climbs
// onto the edge meanwhile, and opens its eyes once the constellation is closed. It all goes
// the same way backwards.
Item {
    id: chart
    width: 720
    height: Launcher.hasList ? 640 : 198 + sheet.messageRoom

    // How dark the screen goes behind the launcher.
    readonly property real backdrop: 0.5
    readonly property int rowHeight: 44

    readonly property int openDuration: 480
    readonly property int closeDuration: 250

    // How far the chart has been drawn: 0 nothing, 1 all of it.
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

    // The sheet leaves room above it for the cat, and below it for the stars of its bottom edge.
    readonly property int perch: 34
    readonly property int foot: 14

    DialRing {
        x: sheet.x + (sheet.width - width) / 2
        y: sheet.y + (sheet.height - height) / 2
        radius: 440
        rotation: -55 * (1 - chart.settling(0, 0.9))
        opacity: chart.during(0, 0.25)
    }

    ChartSheet {
        id: sheet
        y: chart.perch
        width: parent.width
        height: parent.height - chart.perch - chart.foot
        rowHeight: chart.rowHeight
        revealed: frame.descended
    }

    ChartFrame {
        id: frame
        anchors.fill: sheet
        traced: chart.during(0, 0.86)
    }

    // The cat climbs from behind the top edge of the sheet and settles on it.
    Item {
        x: 556 - width / 2
        y: chart.perch - height
        width: cat.width
        height: 112
        clip: true

        Cat {
            id: cat
            size: 96
            y: parent.height - (height / 2 + 0.78 * radius) * chart.settling(0.3, 0.75)
            awake: chart.during(0.86, 1)
        }
    }
}
