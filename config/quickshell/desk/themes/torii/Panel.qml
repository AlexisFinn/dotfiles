import QtQuick

// A dark translucent beam with snow lying along its top, as wide as the row of its content.
// `seed` shapes the drift.
Item {
    id: root

    default property alias content: row.data
    property int padding: 14
    property real seed: 1

    implicitWidth: row.implicitWidth + 2 * padding
    implicitHeight: Theme.panelHeight

    Board {
        anchors.fill: parent
        seed: root.seed
    }

    Row {
        id: row
        anchors.centerIn: parent
        height: parent.height
        spacing: 10
    }
}
