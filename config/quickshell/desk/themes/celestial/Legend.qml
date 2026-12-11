import QtQuick

// A name as the chart writes them: thin spaced capitals over a flourish.
Column {
    id: root

    property alias text: label.text
    property alias size: label.font.pixelSize
    property color tone: Theme.goldPale
    // The widest the name may be before it is cut short.
    property real room: 420

    spacing: 1

    Text {
        id: label
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.min(implicitWidth, root.room)
        elide: Text.ElideRight
        font.family: Theme.font
        font.pixelSize: 14
        font.weight: Font.Light
        font.capitalization: Font.AllUppercase
        font.letterSpacing: 4.5
        color: root.tone
    }

    Flourish {
        anchors.horizontalCenter: parent.horizontalCenter
        tone: Theme.faded(root.tone, 0.7)
    }
}
