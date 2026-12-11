import QtQuick

// The fine line that joins two stars of a constellation, from (fromX, fromY) to (toX, toY). It
// stops `fromGap` and `toGap` short of them, and is drawn from its first end as `drawn` goes
// from 0 to 1.
Rectangle {
    id: root

    property real fromX: 0
    property real fromY: 0
    property real toX: 0
    property real toY: 0
    property real fromGap: 0
    property real toGap: 0
    property real drawn: 1

    readonly property real span: Math.max(Math.hypot(toX - fromX, toY - fromY), 1)

    x: fromX + fromGap * (toX - fromX) / span
    y: fromY + fromGap * (toY - fromY) / span - 0.5
    width: Math.max(0, span - fromGap - toGap) * drawn
    height: 1
    transformOrigin: Item.Left
    rotation: Math.atan2(toY - fromY, toX - fromX) * 180 / Math.PI
    antialiasing: true
    color: Theme.faded(Theme.gold, 0.75)
}
