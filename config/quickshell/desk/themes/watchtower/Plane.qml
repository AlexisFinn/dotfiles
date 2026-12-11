import QtQuick
import "Watch.js" as Watch

// One plane of the country, in a single flat tone, as wide as it is given: a range whose crest
// stays within `relief` of the top of the item, with pines along it when `pineHigh` is set, and
// solid ground below. `summit` raises a mountain about `summitAt` of the way across; `clearing`
// lowers the crest and the pines that far on each side of the middle.
Item {
    id: root

    property color tone: Theme.night
    property real seed: 1
    property real relief: 80
    property real span: 300
    property real pineGap: 30
    property real pineLow: 0
    property real pineHigh: 0
    property real summit: 0
    property real summitAt: 0.5
    property real summitHalf: 400
    property real clearing: 0

    // How tall the part that is drawn is; the ground below it is plain.
    readonly property real band: Math.min(height, relief + summit + pineHigh + 6)

    // How much of the country is left at `x`: nothing in the middle of the clearing, all of it
    // outside.
    function open(x) {
        if (clearing <= 0)
            return 1;
        const t = Math.min(1, Math.abs(x - width / 2) / clearing);
        return t * t * (3 - 2 * t);
    }

    // Where the crest lies at `x`, from the top of the item.
    function lie(x) {
        const peak = summit * Math.max(0, 1 - Math.abs(x - summitAt * width) / summitHalf);
        return band - 3 - peak - relief * Watch.crest(x, seed, span) * (0.3 + 0.7 * open(x));
    }

    Canvas {
        id: crest
        width: parent.width
        height: root.band

        onWidthChanged: requestPaint()

        Connections {
            target: Theme
            function onPaletteChanged() {
                crest.requestPaint();
            }
        }

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            Watch.ridge(ctx, 0, width, height, root.lie, root.tone);
            if (root.pineHigh > 0)
                Watch.treeline(ctx, 0, width, root.lie, root.seed, root.pineGap, root.pineLow, root.pineHigh, root.tone, root.open);
        }
    }

    Rectangle {
        y: root.band - 1
        width: parent.width
        height: parent.height - y
        color: root.tone
    }
}
