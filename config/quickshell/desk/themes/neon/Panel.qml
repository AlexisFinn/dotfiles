import QtQuick

// A sign casing as wide as the row of its content. In the bar it hangs from the cable by two
// wires; `hung` is off for a sign that stands alone.
Item {
    id: root

    default property alias content: row.data
    property int padding: 12
    property bool hung: true
    property alias tone: casing.tone
    property alias edge: casing.edge
    property alias spacing: row.spacing

    implicitWidth: row.implicitWidth + 2 * padding
    implicitHeight: Theme.panelHeight

    Hangers {
        anchors.fill: parent
        visible: root.hung
    }

    Casing {
        id: casing
        anchors.fill: parent
    }

    Row {
        id: row
        anchors.centerIn: parent
        height: parent.height
        spacing: 12
    }
}
