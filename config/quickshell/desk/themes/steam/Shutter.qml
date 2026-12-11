import QtQuick

// One leaf of a hatch: a riveted iron plate with a toothed brass rack along its top, for a
// pinion to drive, and half of a brass lock wheel on the edge where it meets the other leaf.
// `side` is -1 for the left leaf, whose meeting edge is its right one, and 1 for the right leaf.
Item {
    id: root

    property int side: -1
    property real pitch: 15.7

    readonly property int rackHeight: 16
    readonly property real meeting: side < 0 ? width : 0

    Rectangle {
        anchors.fill: parent
        border.width: 1
        border.color: Qt.rgba(0, 0, 0, 0.8)
        gradient: Gradient {
            GradientStop { position: 0; color: Qt.lighter(Theme.iron, 1.5) }
            GradientStop { position: 0.5; color: Qt.lighter(Theme.iron, 1.15) }
            GradientStop { position: 1; color: Theme.ironDark }
        }
    }

    // A sunk panel, which leaves a riveted border around the leaf.
    Rectangle {
        id: panel
        anchors.fill: parent
        anchors.margins: 30
        anchors.topMargin: 30 + root.rackHeight
        radius: 4
        border.width: 1
        border.color: Qt.rgba(0, 0, 0, 0.7)
        gradient: Gradient {
            GradientStop { position: 0; color: Theme.ironDark }
            GradientStop { position: 1; color: Theme.iron }
        }

        Rectangle {
            x: 1
            y: parent.height - 1
            width: parent.width - 2
            height: 1
            color: Qt.rgba(1, 0.9, 0.7, 0.12)
        }
    }

    Repeater {
        model: {
            const spots = [];
            const top = root.rackHeight + 15, bottom = root.height - 15;
            const across = Math.max(1, Math.round((root.width - 30) / 70));
            const down = Math.max(1, Math.round((bottom - top) / 70));
            for (let index = 0; index <= across; index++) {
                const x = 15 + index * (root.width - 30) / across;
                spots.push(Qt.point(x, top), Qt.point(x, bottom));
            }
            for (let index = 1; index < down; index++) {
                const y = top + index * (bottom - top) / down;
                spots.push(Qt.point(15, y), Qt.point(root.width - 15, y));
            }
            return spots;
        }

        Rectangle {
            required property point modelData
            x: modelData.x - 3.5
            y: modelData.y - 3.5
            width: 7
            height: 7
            radius: 3.5
            border.width: 1
            border.color: Qt.rgba(0, 0, 0, 0.7)
            gradient: Gradient {
                GradientStop { position: 0; color: Theme.brassLight }
                GradientStop { position: 1; color: Theme.brassDark }
            }
        }
    }

    Canvas {
        id: rack
        width: parent.width
        height: root.rackHeight

        onWidthChanged: requestPaint()

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            const metal = ctx.createLinearGradient(0, 0, 0, height);
            metal.addColorStop(0, Theme.brassLight);
            metal.addColorStop(0.6, Theme.brass);
            metal.addColorStop(1, Theme.brassDark);
            // The teeth are counted from the meeting edge, so that both racks look alike.
            ctx.beginPath();
            ctx.moveTo(0, height);
            ctx.lineTo(0, 10);
            const count = Math.ceil(width / root.pitch) + 1;
            const first = root.meeting === 0 ? 0 : width - count * root.pitch;
            for (let index = 0; index <= count; index++) {
                const x = first + index * root.pitch;
                ctx.lineTo(x + 0.23 * root.pitch, 10);
                ctx.lineTo(x + 0.37 * root.pitch, 2);
                ctx.lineTo(x + 0.63 * root.pitch, 2);
                ctx.lineTo(x + 0.77 * root.pitch, 10);
            }
            ctx.lineTo(width, 10);
            ctx.lineTo(width, height);
            ctx.closePath();
            ctx.fillStyle = metal;
            ctx.fill();
            ctx.lineWidth = 1;
            ctx.strokeStyle = Qt.rgba(0.08, 0.05, 0.02, 0.9);
            ctx.stroke();
        }
    }

    // The brass strip along the meeting edge.
    Rectangle {
        x: root.side < 0 ? parent.width - width : 0
        y: root.rackHeight
        width: 7
        height: parent.height - y
        border.width: 1
        border.color: Qt.rgba(0.08, 0.05, 0.02, 0.9)
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: root.side < 0 ? Theme.brassLight : Theme.brassDark }
            GradientStop { position: 1; color: root.side < 0 ? Theme.brassDark : Theme.brassLight }
        }
    }

    // This leaf's half of the lock wheel.
    Item {
        readonly property real reach: 58

        x: root.side < 0 ? parent.width - reach : 0
        y: root.rackHeight + (parent.height - root.rackHeight) / 2 - reach
        width: reach
        height: 2 * reach
        clip: true

        Gear {
            x: root.side < 0 ? parent.reach - width / 2 : -width / 2
            anchors.verticalCenter: parent.verticalCenter
            teeth: 20
            spokes: 4
            turn: 45
        }
    }
}
