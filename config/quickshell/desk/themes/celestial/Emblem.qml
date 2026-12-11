import QtQuick

// The mark of something without a picture of its own: a shining star in a ring.
Item {
    id: root

    property color tone: Theme.goldPale

    implicitWidth: 36
    implicitHeight: 36

    Rectangle {
        anchors.fill: parent
        anchors.margins: 0.14 * parent.width
        radius: width / 2
        color: "transparent"
        border.width: 1
        border.color: Theme.faded(root.tone, 0.65)
        antialiasing: true
    }

    Star {
        anchors.fill: parent
        bright: true
        turn: 0.15
        tone: root.tone
    }
}
