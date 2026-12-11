import QtQuick

// A pane of the bar: a slab of night edged with a line of gum, holding a row.
Item {
    id: root

    default property alias content: row.data
    property int padding: 14

    implicitWidth: row.implicitWidth + 2 * padding
    implicitHeight: Theme.panelHeight

    Rectangle {
        anchors.fill: parent
        radius: 10
        color: Theme.panel
        border.width: 1
        border.color: Theme.faded(Theme.gumDeep, 0.6)
    }

    Rectangle {
        x: 12
        y: parent.height - 2
        width: parent.width - 24
        height: 1
        color: Theme.faded(Theme.gum, 0.55)
    }

    Row {
        id: row
        anchors.centerIn: parent
        height: parent.height
        spacing: 12
    }
}
