import QtQuick

// A pane of the bar: a strip of print paper with its ink keyline, holding a row.
Item {
    id: root

    default property alias content: row.data
    property int padding: 14

    implicitWidth: row.implicitWidth + 2 * padding
    implicitHeight: Theme.panelHeight

    Paper {
        // The shadow of the strip falls outside the pane.
        x: -pad
        y: -pad
        width: parent.width + 2 * pad
        height: parent.height + 2 * pad
        pad: 4
        margin: 3
        sky: 0.9
    }

    Row {
        id: row
        anchors.centerIn: parent
        height: parent.height
        spacing: 12
    }
}
