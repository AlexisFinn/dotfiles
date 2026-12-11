import QtQuick

// A night blue board in the bar, as wide as the row of its content.
Rectangle {
    id: root

    default property alias content: row.data
    property int padding: 12

    implicitWidth: row.implicitWidth + 2 * padding
    implicitHeight: Theme.panelHeight
    radius: 3
    color: Theme.wall
    border.width: 1
    border.color: Theme.rim

    Row {
        id: row
        anchors.centerIn: parent
        height: parent.height
        spacing: 12
    }
}
