import QtQuick

// A night blue board of whatever size it is given, edged with a fine line, with a strip of
// ranges and pines along its bottom. `seed` shapes the strip, `country` is how tall it stands;
// 0 leaves the board bare.
Rectangle {
    id: root

    property real seed: 1
    property int country: 22

    radius: 3
    color: Theme.wall
    border.width: 1
    border.color: Theme.rim
    clip: true

    Treeline {
        x: 1
        y: parent.height - height - 1
        width: parent.width - 2
        height: root.country
        visible: root.country > 0
        seed: root.seed
    }
}
