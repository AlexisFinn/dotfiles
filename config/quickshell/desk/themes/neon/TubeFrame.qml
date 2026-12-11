import QtQuick

// A neon tube bent into a rounded frame along the edge of the item. Without current it is an
// outline of `glass`; as `lit` goes to 1 it takes its colour, a white-hot heart and a halo on
// both sides.
Item {
    id: frame

    property color color: Theme.ember
    property color glass: Theme.dead
    property real lit: 1
    property real radius: 5
    property real girth: 2

    Rectangle {
        anchors.fill: parent
        radius: frame.radius
        color: "transparent"
        border.width: frame.girth
        border.color: frame.glass
    }

    Item {
        anchors.fill: parent
        visible: frame.lit > 0
        opacity: frame.lit

        Rectangle {
            anchors.fill: parent
            anchors.margins: -5
            radius: frame.radius + 5
            color: "transparent"
            border.width: frame.girth + 10
            border.color: Theme.faded(frame.color, 0.09)
        }

        Rectangle {
            anchors.fill: parent
            anchors.margins: -2.5
            radius: frame.radius + 2.5
            color: "transparent"
            border.width: frame.girth + 5
            border.color: Theme.faded(frame.color, 0.22)
        }

        Rectangle {
            anchors.fill: parent
            radius: frame.radius
            color: "transparent"
            border.width: frame.girth
            border.color: frame.color
        }

        Rectangle {
            anchors.fill: parent
            anchors.margins: frame.girth * 0.3
            radius: frame.radius - frame.girth * 0.3
            color: "transparent"
            border.width: Math.max(1, frame.girth * 0.4)
            border.color: Theme.faded(Theme.hot(frame.color), 0.9)
        }
    }
}
