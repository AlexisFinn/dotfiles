import QtQuick

// The title of a plate: capitals in the white of the teeth between two cut stones.
Row {
    id: root

    property string text
    property string family: "teal"

    spacing: 12

    Shard {
        anchors.verticalCenter: parent.verticalCenter
        family: root.family
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: root.text
        font.family: Theme.titleFont
        font.pixelSize: 13
        font.weight: Font.ExtraBold
        font.capitalization: Font.AllUppercase
        font.letterSpacing: 3
        color: Theme.bone
    }

    Shard {
        anchors.verticalCenter: parent.verticalCenter
        family: root.family
    }
}
