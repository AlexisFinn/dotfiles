import QtQuick

// A ranger sign: a board of dark timber with pointed ends, bolted at both ends, that hangs by
// two rods from whatever is above it. It is as wide as the row of its content.
Item {
    id: root

    default property alias content: row.data
    property int padding: 26
    // How long the rods are, above the board.
    property int hang: 0
    property int boardHeight: 28

    // How far each end tapers to its point.
    readonly property int point: boardHeight / 2 - 2

    implicitWidth: row.implicitWidth + 2 * padding
    implicitHeight: hang + boardHeight

    Repeater {
        model: [root.point + 14, root.width - root.point - 17]

        Rectangle {
            required property real modelData
            x: modelData
            width: 3
            height: root.hang + 4
            color: Theme.timberLight
            visible: root.hang > 0
        }
    }

    // Each end is a square on its corner, half hidden by the board.
    Repeater {
        model: [root.point, root.width - root.point]

        Rectangle {
            required property real modelData
            x: modelData - width / 2
            y: root.hang + (root.boardHeight - height) / 2
            width: root.boardHeight * Math.SQRT1_2
            height: width
            rotation: 45
            color: Theme.timber
            border.width: 1
            border.color: Theme.timberLight
        }
    }

    Rectangle {
        x: root.point
        y: root.hang
        width: parent.width - 2 * root.point
        height: root.boardHeight
        color: Theme.timber

        Repeater {
            model: [0, parent.height - 1]

            Rectangle {
                required property real modelData
                y: modelData
                width: parent.width
                height: 1
                color: Theme.timberLight
            }
        }

        Repeater {
            model: [2, parent.width - 6]

            Rectangle {
                required property real modelData
                x: modelData
                anchors.verticalCenter: parent.verticalCenter
                width: 4
                height: 4
                radius: 2
                color: Theme.timberLight
            }
        }
    }

    Row {
        id: row
        anchors.horizontalCenter: parent.horizontalCenter
        y: root.hang
        height: root.boardHeight
        spacing: 10
    }
}
