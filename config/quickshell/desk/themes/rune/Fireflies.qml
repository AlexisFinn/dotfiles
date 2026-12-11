import QtQuick
import "Rune.js" as Rune

// Fireflies adrift over the whole item: each one wanders about a place of its own and glows
// brighter and dimmer as it goes. They stand still while `running` is off.
Item {
    id: swarm

    property bool running: false
    property int count: 24

    Repeater {
        model: swarm.count

        Item {
            id: fly

            required property int index
            readonly property real seed: index * 5.3 + 2
            readonly property real size: 2 + 2.4 * Rune.noise(seed)

            // Once round its path, from 0 to 1.
            property real drift: 0

            x: swarm.width * Rune.noise(seed + 1) + (30 + 70 * Rune.noise(seed + 2)) * Math.sin(2 * Math.PI * (drift + Rune.noise(seed + 3)))
            y: swarm.height * (0.1 + 0.82 * Rune.noise(seed + 4)) + (20 + 40 * Rune.noise(seed + 5)) * Math.sin(2 * Math.PI * (2 * drift + Rune.noise(seed + 6)))
            opacity: 0.6 + 0.4 * Math.sin(2 * Math.PI * (3 * drift + Rune.noise(seed + 7)))

            Rectangle {
                anchors.centerIn: parent
                width: fly.size * 5
                height: width
                radius: width / 2
                color: Theme.faded(Theme.rune, 0.16)
            }

            Rectangle {
                anchors.centerIn: parent
                width: fly.size * 2.2
                height: width
                radius: width / 2
                color: Theme.faded(Theme.rune, 0.3)
            }

            Rectangle {
                anchors.centerIn: parent
                width: fly.size
                height: width
                radius: width / 2
                color: Theme.runeCore
            }

            NumberAnimation on drift {
                from: 0
                to: 1
                duration: 16000 + 14000 * Rune.noise(fly.seed + 8)
                loops: Animation.Infinite
                running: swarm.running
            }
        }
    }
}
