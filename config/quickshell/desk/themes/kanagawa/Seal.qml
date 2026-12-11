import QtQuick

// A carved seal pressed in vermilion: a square with one character left in the colour of the
// paper.
Rectangle {
    id: root

    property string character: "波"
    property int size: 26
    property color tint: Theme.seal

    width: size
    height: size
    radius: size * 0.14
    color: tint
    border.width: 1
    border.color: Qt.darker(tint, 1.35)

    Text {
        anchors.centerIn: parent
        text: root.character
        font.family: Theme.kanjiFont
        font.pixelSize: root.size * 0.66
        font.weight: Font.Bold
        color: Theme.paper
    }
}
