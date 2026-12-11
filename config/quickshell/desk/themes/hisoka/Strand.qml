import QtQuick

// A gauge: its name, a strand of gum stretched between two pins as far as the reading, and
// the reading. From `alertAbove` up the gum turns red.
Row {
    id: root

    property string label
    property real fraction: 0
    property real alertAbove: 2
    property string value

    readonly property bool alert: fraction >= alertAbove

    spacing: 6

    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: root.label
        font.family: Theme.labelFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: Theme.textDim
    }

    Item {
        anchors.verticalCenter: parent.verticalCenter
        width: 46
        height: 10

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            height: 2
            radius: 1
            color: Theme.stone
        }

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            x: parent.width - width
            width: 4
            height: 4
            radius: 2
            color: Theme.textDim
        }

        Gum {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.max(height, Math.min(1, Math.max(0, root.fraction)) * parent.width)
            height: 7
            tint: root.alert ? Theme.red : Theme.gum
            deep: root.alert ? Qt.darker(Theme.red, 1.4) : Theme.gumDeep
        }
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        // Wide enough for any reading, so that the pane keeps its width.
        width: 38
        text: root.value
        font.family: Theme.valueFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.alert ? Theme.red : Theme.text
    }
}
