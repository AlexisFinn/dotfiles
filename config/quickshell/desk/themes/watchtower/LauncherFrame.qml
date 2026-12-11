import QtQuick

// The country behind the launcher, across the whole width of the screen: the glow of the
// horizon, then six planes of ranges and pines, from the far blue summit to the dark wood in
// front, with a clearing in the middle where the lookout stands. The planes come up from the
// bottom edge one after the other as `shown` goes from 0 to 1, the far ones first and the
// near ones faster.
Item {
    id: frame

    // How far the launcher has come out: 0 away, 1 in place.
    property real shown: 0

    // `shown` slows down as it nears 1; this is the time gone by, from 0 to 1 at an even pace.
    readonly property real clock: 1 - Math.pow(1 - shown, 1 / 3)

    // How far a plane has come up, when it rises while the clock goes from `from` to `to`.
    function risen(from: real, to: real): real {
        return 1 - Math.pow(1 - Math.max(0, Math.min(1, (clock - from) / (to - from))), 3);
    }

    // The glow of the horizon stands above the far range and comes up with it.
    Rectangle {
        y: far.y + far.band - height
        width: parent.width
        height: 560
        gradient: Gradient {
            GradientStop { position: 0; color: Theme.faded(Theme.horizon, 0) }
            GradientStop { position: 1; color: Theme.faded(Theme.horizon, 0.55) }
        }
    }

    Plane {
        id: far
        y: parent.height - height * frame.risen(0, 0.62)
        width: parent.width
        height: 560
        tone: Theme.rangeFar
        seed: 9
        relief: 110
        span: 290
        summit: 200
        summitAt: 0.46
        summitHalf: 420
    }

    Plane {
        y: parent.height - height * frame.risen(0.05, 0.64)
        width: parent.width
        height: 420
        tone: Theme.rangeBlue
        seed: 2
        relief: 130
        span: 260
    }

    Plane {
        y: parent.height - height * frame.risen(0.1, 0.66)
        width: parent.width
        height: 340
        tone: Theme.rangeViolet
        seed: 3
        relief: 100
        span: 210
        pineGap: 13
        pineLow: 6
        pineHigh: 17
    }

    Plane {
        y: parent.height - height * frame.risen(0.15, 0.68)
        width: parent.width
        height: 262
        tone: Theme.rangeMagenta
        seed: 4
        relief: 80
        span: 240
        pineGap: 17
        pineLow: 12
        pineHigh: 34
    }

    Plane {
        y: parent.height - height * frame.risen(0.2, 0.7)
        width: parent.width
        height: 196
        tone: Theme.rangePlum
        seed: 5
        relief: 60
        span: 280
        pineGap: 24
        pineLow: 22
        pineHigh: 62
        clearing: 470
    }

    Plane {
        y: parent.height - height * frame.risen(0.25, 0.72)
        width: parent.width
        height: 160
        tone: Theme.night
        seed: 6
        relief: 34
        span: 320
        pineGap: 34
        pineLow: 36
        pineHigh: 96
        clearing: 520
    }
}
