import QtQuick

// A translucent dark pane the vine runs behind: an ink outline, then a fine sage keyline.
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
        radius: 15
        color: "black"
        opacity: 0.3
    }

    Rectangle {
        anchors.fill: parent
        radius: 15
        color: Theme.panel
        border.width: 1
        border.color: Theme.faded(Theme.ink, 0.8)
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: 2
        radius: 13
        color: "transparent"
        border.width: 1
        border.color: Theme.faded(Theme.leaf, 0.38)
    }

    Row {
        id: row
        anchors.centerIn: parent
        height: parent.height
        spacing: 10
    }
}
