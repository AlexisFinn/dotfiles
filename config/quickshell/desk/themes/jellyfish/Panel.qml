import QtQuick

// A housing of the bar, as wide as the row of its content.
Item {
    id: root

    default property alias content: row.data
    property int padding: 12
    property alias spacing: row.spacing

    implicitWidth: row.implicitWidth + 2 * padding
    implicitHeight: Theme.panelHeight

    Casing {
        anchors.fill: parent
    }

    Row {
        id: row
        anchors.centerIn: parent
        height: parent.height
        spacing: 12
    }
}
