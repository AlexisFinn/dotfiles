import QtQuick
import "Sky.js" as Sky

// The cat of the chart, curled up in a ball of bristling fur `size` across, with two ivory eyes
// that open as `awake` goes from 0 to 1. The fur is painted once; only the eyelids move.
Item {
    id: root

    property real size: 72
    property real awake: 1
    // How large the eyes are drawn, 1 as on the chart.
    property real eyes: 1

    readonly property real radius: size / 2

    // The fur bristles out of the ball, and the ears rise above it.
    implicitWidth: Math.ceil(size * 1.3)
    implicitHeight: implicitWidth

    Canvas {
        anchors.fill: parent

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            Sky.furBall(ctx, width / 2, height / 2, root.radius, Theme.fur);
        }
    }

    Repeater {
        model: 2

        Item {
            id: eye

            required property int index

            width: 0.34 * root.radius * root.eyes
            height: 0.25 * root.radius * root.eyes
            x: root.width / 2 - 0.36 * root.radius + (index - 0.5) * (width + 0.1 * root.radius) - width / 2
            y: root.height / 2 - 0.12 * root.radius - height / 2

            // The closed lid: a dark line across the fur.
            Rectangle {
                anchors.centerIn: parent
                width: parent.width
                height: Math.max(1, 0.2 * parent.height)
                radius: height / 2
                color: Theme.fur.deep
                opacity: 1 - root.awake
            }

            Rectangle {
                anchors.fill: parent
                radius: height / 2
                color: Theme.ivory
                border.width: eye.width >= 12 ? 1 : 0
                border.color: Theme.fur.deep
                antialiasing: true
                visible: root.awake > 0
                transform: Scale {
                    origin.y: eye.height / 2
                    yScale: root.awake
                }

                Rectangle {
                    anchors.centerIn: parent
                    width: Math.max(1, 0.15 * eye.width)
                    height: 0.74 * eye.height
                    radius: width / 2
                    color: "#15120e"
                    antialiasing: true
                }
            }
        }
    }
}
