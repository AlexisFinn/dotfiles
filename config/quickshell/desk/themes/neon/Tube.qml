import QtQuick

// A straight neon tube, as long and as thick as the item. Without current it is a length of
// `glass`; as `lit` goes to 1 it takes its colour, a white-hot heart and a halo, which spills
// out of the item.
Item {
    id: tube

    property color color: Theme.ember
    property color glass: Theme.dead
    property real lit: 1

    readonly property real girth: Math.min(width, height)

    implicitWidth: 3
    implicitHeight: 3

    Rectangle {
        anchors.fill: parent
        radius: tube.girth / 2
        color: tube.glass
    }

    Item {
        anchors.fill: parent
        visible: tube.lit > 0
        opacity: tube.lit

        Rectangle {
            anchors.fill: parent
            anchors.margins: -5
            radius: tube.girth / 2 + 5
            color: Theme.faded(tube.color, 0.1)
        }

        Rectangle {
            anchors.fill: parent
            anchors.margins: -2.5
            radius: tube.girth / 2 + 2.5
            color: Theme.faded(tube.color, 0.26)
        }

        Rectangle {
            anchors.fill: parent
            radius: tube.girth / 2
            color: tube.color
        }

        Rectangle {
            anchors.centerIn: parent
            width: parent.width - tube.girth * 0.6
            height: parent.height - tube.girth * 0.6
            radius: height / 2
            color: Theme.hot(tube.color)
        }
    }
}
