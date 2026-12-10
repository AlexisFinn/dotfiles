import QtQuick

// A translucent dark pane with a dusk keyline, its top edge catching the light of the window.
Item {
    id: root

    default property alias content: row.data
    property int padding: 14

    implicitWidth: row.implicitWidth + 2 * padding
    implicitHeight: Theme.panelHeight

    Rectangle {
        x: 1
        y: 2
        width: parent.width
        height: parent.height
        radius: 10
        color: "black"
        opacity: 0.3
    }

    Rectangle {
        anchors.fill: parent
        radius: 10
        color: Theme.panel
        border.width: 1
        border.color: Theme.faded(Theme.duskDeep, 0.45)
    }

    Rectangle {
        x: 10
        y: 1
        width: parent.width - 20
        height: 1
        color: Theme.faded(Theme.dusk, 0.5)
    }

    Row {
        id: row
        anchors.centerIn: parent
        height: parent.height
        spacing: 10
    }
}
