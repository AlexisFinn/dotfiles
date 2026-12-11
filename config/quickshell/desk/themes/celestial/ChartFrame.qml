import QtQuick
import "Sky.js" as Sky

// The frame of the launcher sheet, traced as a constellation: two pens leave the middle of the
// top edge, one each way, run down the sides and meet in the middle of the bottom edge, as
// `traced` goes from 0 to 1. Each star on their way lights up as a pen reaches it, and a fine
// line is drawn from it to the next.
Item {
    id: frame

    property real traced: 1

    readonly property real half: width / 2
    // How long the way of each pen is, and how far along it they are.
    readonly property real total: width + height
    readonly property real reach: traced * total
    // How far down the sides the pens have come.
    readonly property real descended: Math.max(0, Math.min(height, reach - half))

    // The stars on the way of each pen: how far along it, and how large. The right pen draws
    // the two stars the pens share.
    readonly property var rightWay: [[0, 11], [half, 30], [half + 0.4 * height, 15], [half + height, 22], [total - 0.42 * half, 10], [total, 14]]
    readonly property var leftWay: [[0, 0], [0.52 * half, 10], [half, 22], [half + 0.66 * height, 14], [half + height, 30], [total, 0]]

    // Where a pen stands after `along` of its way; `pen` is 1 for the right one, -1 for the left.
    function place(pen, along) {
        if (along <= half)
            return Qt.point(half + pen * along, 0);
        if (along <= half + height)
            return Qt.point(half + pen * half, along - half);
        return Qt.point(half + pen * (total - along), height);
    }

    function stars(pen, way) {
        return way.map((stop, index) => ({
                    at: stop[0],
                    size: stop[1],
                    spot: place(pen, stop[0]),
                    turn: 1.2 * Sky.noise(pen * 3 + index * 1.7)
                }));
    }

    function lines(pen, way) {
        return way.slice(1).map((stop, index) => ({
                    at: way[index][0],
                    length: stop[0] - way[index][0],
                    from: place(pen, way[index][0]),
                    to: place(pen, stop[0]),
                    fromGap: 0.62 * way[index][1] + 2,
                    toGap: 0.62 * stop[1] + 2
                }));
    }

    Repeater {
        model: frame.lines(1, frame.rightWay).concat(frame.lines(-1, frame.leftWay))

        Link {
            required property var modelData
            fromX: modelData.from.x
            fromY: modelData.from.y
            toX: modelData.to.x
            toY: modelData.to.y
            fromGap: modelData.fromGap
            toGap: modelData.toGap
            drawn: Math.max(0, Math.min(1, (frame.reach - modelData.at) / modelData.length))
            color: Theme.faded(Theme.gold, 0.85)
        }
    }

    Repeater {
        model: frame.stars(1, frame.rightWay).concat(frame.stars(-1, frame.leftWay)).filter(star => star.size > 0)

        Star {
            required property var modelData
            readonly property real lit: Math.max(0, Math.min(1, (frame.reach - modelData.at) / 26 + (modelData.at === 0 ? 0.5 : 0)))

            x: modelData.spot.x - width / 2
            y: modelData.spot.y - height / 2
            width: modelData.size
            turn: modelData.turn
            tone: modelData.size > 24 ? Theme.goldPale : Theme.gold
            opacity: lit
            scale: 0.4 + 0.6 * lit
        }
    }
}
