import QtQuick

// The casing of a sign: a box of dark metal, lighter along its top edge. `tone` is its metal
// and `edge` its worn rim.
Rectangle {
    id: casing

    property color tone: Theme.metal
    property color edge: Theme.metalLight

    radius: 4
    border.width: 1
    border.color: Theme.faded(edge, 0.7)
    gradient: Gradient {
        GradientStop { position: 0; color: Qt.lighter(casing.tone, 1.5) }
        GradientStop { position: 0.2; color: casing.tone }
        GradientStop { position: 1; color: Qt.darker(casing.tone, 1.5) }
    }

    Rectangle {
        x: casing.radius
        y: 1
        width: parent.width - 2 * x
        height: 1
        color: Theme.faded(casing.edge, 0.5)
    }
}
