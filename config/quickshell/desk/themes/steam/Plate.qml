import QtQuick

// A wall plate of dark iron in a brass bezel, riveted along its edges: what the panels of the
// session are built on. Its shadow falls outside, to the right and below. `alarm` rings the
// plate in red, inside a copper bezel.
Item {
    id: root

    default property alias content: face.data
    property bool alarm: false

    // About how far apart the rivets stand along an edge.
    property real pitch: 60

    readonly property real rim: 3

    // Where the rivets stand: evenly along the top and the bottom, then down both sides.
    readonly property var rivets: {
        const inset = rim + 6;
        const wide = width - 2 * inset;
        const tall = height - 2 * inset;
        const across = Math.max(1, Math.round(wide / pitch));
        const down = Math.max(1, Math.round(tall / pitch));
        const spots = [];
        for (let i = 0; i <= across; i++) {
            spots.push(Qt.point(inset + i * wide / across, inset));
            spots.push(Qt.point(inset + i * wide / across, inset + tall));
        }
        for (let i = 1; i < down; i++) {
            spots.push(Qt.point(inset, inset + i * tall / down));
            spots.push(Qt.point(inset + wide, inset + i * tall / down));
        }
        return spots;
    }

    Rectangle {
        x: 2
        y: 3
        width: parent.width
        height: parent.height
        radius: 9
        color: "black"
        opacity: 0.4
    }

    Rectangle {
        anchors.fill: parent
        radius: 9
        gradient: Gradient {
            GradientStop { position: 0; color: root.alarm ? Theme.copperLight : Theme.brassLight }
            GradientStop { position: 0.45; color: root.alarm ? Theme.copper : Theme.brass }
            GradientStop { position: 1; color: root.alarm ? Theme.copperDark : Theme.brassDark }
        }
    }

    Rectangle {
        id: face
        anchors.fill: parent
        anchors.margins: root.rim
        radius: 6.5
        border.color: Qt.rgba(0, 0, 0, 0.55)
        border.width: 1
        gradient: Gradient {
            GradientStop { position: 0; color: Qt.lighter(Theme.iron, 1.25) }
            GradientStop { position: 0.5; color: Theme.iron }
            GradientStop { position: 1; color: Theme.ironDark }
        }
    }

    // The red ring of an alarm: a sharp line in a wider, fainter one.
    Repeater {
        model: root.alarm ? [[3, 0.2], [1, 0.8]] : []

        Rectangle {
            required property var modelData
            anchors.fill: parent
            anchors.margins: root.rim + 2
            radius: 5
            color: "transparent"
            border.width: modelData[0]
            border.color: Qt.rgba(Theme.alert.r, Theme.alert.g, Theme.alert.b, modelData[1])
        }
    }

    Repeater {
        model: root.rivets

        Rectangle {
            required property point modelData
            x: modelData.x - 2
            y: modelData.y - 2
            width: 4
            height: 4
            radius: 2
            gradient: Gradient {
                GradientStop { position: 0; color: Theme.brassLight }
                GradientStop { position: 1; color: Theme.brassDark }
            }
        }
    }
}
