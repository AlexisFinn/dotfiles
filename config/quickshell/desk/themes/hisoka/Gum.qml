import QtQuick

// A strand of gum: pink and glossy, stretched to the width it is given.
Rectangle {
    id: root

    property color tint: Theme.gum
    property color deep: Theme.gumDeep

    height: 8
    radius: height / 2
    gradient: Gradient {
        GradientStop { position: 0; color: Qt.lighter(root.tint, 1.25) }
        GradientStop { position: 0.45; color: root.tint }
        GradientStop { position: 1; color: root.deep }
    }

    // The gloss along the top of the strand.
    Rectangle {
        x: parent.radius
        y: Math.max(1, parent.height * 0.18)
        width: Math.max(0, parent.width - 2 * parent.radius)
        height: Math.max(1, parent.height * 0.2)
        radius: height / 2
        color: "white"
        opacity: 0.55
    }
}
