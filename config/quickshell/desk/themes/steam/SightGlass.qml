import QtQuick

// A level gauge: a glass tube between two brass caps, filled with glowing liquid up to
// `fraction` of its length, over an engraved scale of ten divisions.
Item {
    id: root

    property real fraction: 0
    property color tint: Theme.glow
    property color tintDeep: Theme.glowDeep

    readonly property real cap: 8

    implicitWidth: 190
    implicitHeight: 26

    Rectangle {
        id: glass
        x: root.cap - 1
        y: 3
        width: parent.width - 2 * x
        height: 10
        radius: 3
        border.width: 1
        border.color: Qt.rgba(Theme.brass.r, Theme.brass.g, Theme.brass.b, 0.55)
        gradient: Gradient {
            GradientStop { position: 0; color: Qt.rgba(0.13, 0.08, 0.05, 1) }
            GradientStop { position: 1; color: Qt.rgba(0.03, 0.02, 0.01, 1) }
        }
    }

    Rectangle {
        x: root.cap
        y: glass.y + 2
        width: (root.width - 2 * root.cap) * Math.min(Math.max(root.fraction, 0), 1)
        height: glass.height - 4
        radius: 1
        gradient: Gradient {
            GradientStop { position: 0; color: Qt.lighter(root.tint, 1.25) }
            GradientStop { position: 0.45; color: root.tint }
            GradientStop { position: 1; color: root.tintDeep }
        }
    }

    // Reflection along the glass.
    Rectangle {
        x: root.cap + 2
        y: glass.y + 2
        width: parent.width - 2 * x
        height: 1
        color: "white"
        opacity: 0.2
    }

    Repeater {
        model: [0, root.width - root.cap]

        Rectangle {
            required property real modelData
            x: modelData
            y: 0
            width: root.cap
            height: 16
            radius: 1.5
            border.width: 1
            border.color: Theme.ironDark
            gradient: Gradient {
                GradientStop { position: 0; color: Theme.brassDark }
                GradientStop { position: 0.3; color: Theme.brassLight }
                GradientStop { position: 0.6; color: Theme.brass }
                GradientStop { position: 1; color: Theme.brassDark }
            }
        }
    }

    Repeater {
        model: 11

        Rectangle {
            required property int index
            x: Math.round(root.cap + index * (root.width - 2 * root.cap - 1) / 10)
            y: 18
            width: 1
            height: index % 5 === 0 ? 7 : 4
            color: Theme.brassLight
            opacity: index % 5 === 0 ? 0.9 : 0.55
        }
    }
}
