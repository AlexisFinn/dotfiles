import QtQuick

// A cartouche of the chart, of whatever size it is given: night blue inside a fine gold rule
// doubled by a fainter one, with a gold lozenge set on each corner.
Item {
    id: root

    property color tone: Theme.panel
    property color rule: Theme.gold

    Rectangle {
        anchors.fill: parent
        radius: 2
        color: root.tone
        border.width: 1
        border.color: Theme.faded(root.rule, 0.7)
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: 3
        color: "transparent"
        border.width: 1
        border.color: Theme.faded(root.rule, 0.2)
    }

    Repeater {
        model: 4

        Rectangle {
            required property int index
            x: (index % 2 ? root.width - 0.5 : 0.5) - width / 2
            y: (index > 1 ? root.height - 0.5 : 0.5) - height / 2
            width: 5
            height: 5
            rotation: 45
            antialiasing: true
            color: root.rule
        }
    }
}
