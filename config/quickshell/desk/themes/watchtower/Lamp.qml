import QtQuick

// A small lit window with its cross of glazing bars: what stands for a sender that has no
// picture. `tone` is the light behind it.
Rectangle {
    id: root

    property color tone: Theme.glow

    implicitWidth: 30
    implicitHeight: 30
    radius: 2
    color: tone
    border.width: 2
    border.color: Theme.night

    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        width: 2
        height: parent.height
        color: Theme.night
    }

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: 2
        color: Theme.night
    }
}
