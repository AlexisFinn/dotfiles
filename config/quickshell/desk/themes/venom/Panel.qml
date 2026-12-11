import QtQuick

// A plate as wide as the row of its content.
Item {
    id: root

    default property alias content: row.data
    property int padding: 14
    property alias spacing: row.spacing
    property alias seed: plate.seed
    property alias cut: plate.cut
    property alias spark: plate.spark

    implicitWidth: row.implicitWidth + 2 * padding
    implicitHeight: Theme.panelHeight

    Plate {
        id: plate
        anchors.fill: parent
        cut: 9
    }

    Row {
        id: row
        anchors.centerIn: parent
        height: parent.height
        spacing: 12
    }
}
