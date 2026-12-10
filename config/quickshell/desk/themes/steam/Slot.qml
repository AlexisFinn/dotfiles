import QtQuick

// A dark slot cut in a worn brass bar: where an answer is typed. What it is given stands in
// the slot.
Item {
    id: root

    default property alias content: slot.data

    implicitHeight: 44

    Image {
        anchors.fill: parent
        source: Qt.resolvedUrl("assets/bar.jpg")
        mipmap: true
    }

    Rectangle {
        anchors.fill: parent
        color: "transparent"
        border.width: 1
        border.color: Qt.rgba(0, 0, 0, 0.75)
    }

    Rectangle {
        id: slot
        anchors.fill: parent
        anchors.margins: 7
        radius: 3
        color: Qt.rgba(0.05, 0.03, 0.02, 0.92)
        border.width: 1
        border.color: Qt.rgba(0, 0, 0, 0.9)

        Rectangle {
            x: 1
            y: parent.height - 1
            width: parent.width - 2
            height: 1
            color: Qt.rgba(Theme.gilt.r, Theme.gilt.g, Theme.gilt.b, 0.4)
        }
    }
}
