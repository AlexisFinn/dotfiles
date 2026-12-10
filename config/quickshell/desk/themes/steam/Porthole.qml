import QtQuick

// A round window in a screwed brass bezel, like the one of the gauges, over a glass lit from
// behind: `level` goes from 0 (dark) to 1 (fully lit). What it is given shows in front of the
// glass.
Item {
    id: root

    default property alias content: window.data
    property real level: 0
    property color tint: Theme.glow

    readonly property real ring: 5

    implicitWidth: 52
    implicitHeight: 52

    Rectangle {
        x: 1
        y: 2
        width: parent.width
        height: parent.height
        radius: width / 2
        color: "black"
        opacity: 0.4
    }

    Rectangle {
        anchors.fill: parent
        radius: width / 2
        border.width: 1
        border.color: Theme.ironDark
        gradient: Gradient {
            GradientStop { position: 0; color: Theme.brassLight }
            GradientStop { position: 0.45; color: Theme.brass }
            GradientStop { position: 1; color: Theme.brassDark }
        }
    }

    Repeater {
        model: 6

        Rectangle {
            required property int index
            readonly property real angle: (index * 60 + 30) * Math.PI / 180
            x: root.width / 2 + (root.width / 2 - 2.9) * Math.cos(angle) - 1.3
            y: root.height / 2 + (root.height / 2 - 2.9) * Math.sin(angle) - 1.3
            width: 2.6
            height: 2.6
            radius: 1.3
            color: Theme.brassDark

            Rectangle {
                x: 0.4
                y: 0.4
                width: 1.2
                height: 1.2
                radius: 0.6
                color: Theme.brassLight
            }
        }
    }

    Rectangle {
        id: glass
        anchors.fill: parent
        anchors.margins: root.ring
        radius: width / 2
        border.width: 1
        border.color: Qt.rgba(0, 0, 0, 0.75)
        color: Qt.tint(Theme.ironDark, Qt.rgba(root.tint.r, root.tint.g, root.tint.b, 0.1 + 0.3 * root.level))
    }

    // The lamp behind the glass, brighter towards the middle.
    Repeater {
        model: [0.86, 0.64, 0.4]

        Rectangle {
            required property real modelData
            anchors.centerIn: parent
            width: glass.width * modelData
            height: width
            radius: width / 2
            color: Qt.lighter(root.tint, 1.2)
            opacity: 0.3 * root.level
        }
    }

    Item {
        id: window
        anchors.fill: glass
    }

    // Reflection on the domed glass.
    Rectangle {
        x: parent.width * 0.27
        y: parent.height * 0.2
        width: parent.width * 0.26
        height: parent.height * 0.08
        radius: height / 2
        rotation: -30
        color: "white"
        opacity: 0.22
    }
}
