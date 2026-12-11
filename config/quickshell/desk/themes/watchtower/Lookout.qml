import QtQuick

// The cabin of a lookout in the bar, as wide as the row of its content: a wall under a pagoda
// roof, on the deck of its gallery. What it holds are its windows.
Item {
    id: root

    default property alias content: row.data
    property int padding: 7

    // How far the eaves and the deck reach beyond the wall.
    readonly property int eaves: 12
    readonly property int roofHeight: Theme.panelTop

    implicitWidth: row.implicitWidth + 2 * padding + 2 * eaves
    implicitHeight: Theme.barHeight

    Rectangle {
        id: wall
        x: root.eaves
        y: root.roofHeight - 1
        width: parent.width - 2 * root.eaves
        height: Theme.panelTop + Theme.panelHeight - y
        color: Theme.wall
    }

    Roof {
        width: parent.width
        height: root.roofHeight
        spire: 0
        lift: 2
        ridge: width - 4 * root.eaves
        light: Theme.rim
    }

    Row {
        id: row
        anchors.horizontalCenter: wall.horizontalCenter
        y: Theme.panelTop
        height: Theme.panelHeight
        spacing: 4
    }

    Rectangle {
        id: deck
        x: 2
        y: wall.y + wall.height
        width: parent.width - 4
        height: 3
        color: Theme.night
        border.width: 0

        Rectangle {
            width: parent.width
            height: 1
            color: Theme.rim
        }
    }
}
