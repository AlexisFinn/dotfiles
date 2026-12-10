import QtQuick

// The slotted head of a brass screw. `turn` is the angle of its slot, in degrees.
Rectangle {
    id: root

    property real turn: 30

    width: 8
    height: 8
    radius: width / 2
    border.width: 1
    border.color: Qt.rgba(0.1, 0.06, 0.02, 0.85)
    gradient: Gradient {
        GradientStop { position: 0; color: Qt.hsla(0.118, 0.6, 0.72, 1) }
        GradientStop { position: 1; color: Qt.hsla(0.1, 0.5, 0.3, 1) }
    }

    Rectangle {
        anchors.centerIn: parent
        width: parent.width - 2
        height: 1
        rotation: root.turn
        color: Qt.rgba(0.1, 0.06, 0.02, 0.8)
    }
}
