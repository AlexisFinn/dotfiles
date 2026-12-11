import QtQuick

// The two wires a sign of the bar hangs by, from the cable above it down to its top edge, each
// under a clamp on the cable. It fills the sign it holds.
Item {
    id: hangers

    readonly property int rise: Theme.panelTop - Theme.cableLevel
    property int inset: 9

    Repeater {
        model: 2

        Rectangle {
            required property int index
            x: index === 0 ? hangers.inset : hangers.width - hangers.inset - width
            y: -hangers.rise
            width: 1.5
            height: hangers.rise + 1
            color: Theme.cable

            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                y: -2
                width: 5
                height: 4
                radius: 1
                color: Theme.metalLight
            }
        }
    }
}
