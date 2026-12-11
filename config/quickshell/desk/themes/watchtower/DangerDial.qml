import QtQuick
import "Watch.js" as Watch

// A fire danger dial: a half ring of sectors from low to extreme, and a needle that swings from
// the left to the right as `fraction` goes from 0 to 1, by whole steps. `alerting` turns the
// needle to ember.
Item {
    id: root

    property real fraction: 0
    property bool alerting: false
    property int steps: 20

    readonly property real reach: width / 2
    // The needle only moves when the reading passes a step.
    readonly property real swing: Math.round(Math.min(Math.max(fraction, 0), 1) * steps) / steps

    implicitWidth: 32
    implicitHeight: width / 2 + 3

    Canvas {
        id: face
        width: parent.width
        height: root.reach

        onWidthChanged: requestPaint()

        Connections {
            target: Theme
            function onPaletteChanged() {
                face.requestPaint();
            }
        }

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            Watch.dialFace(ctx, width / 2, height, root.reach * 0.56, root.reach, Theme.danger, 0.07);
        }
    }

    Rectangle {
        id: needle
        x: root.reach - width / 2
        y: root.reach - height
        width: Math.max(2, root.reach * 0.13)
        height: root.reach * 0.9
        radius: width / 2
        color: root.alerting ? Theme.ember : Theme.moon
        transformOrigin: Item.Bottom
        rotation: -90 + 180 * root.swing
    }

    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        y: root.reach - height / 2
        width: Math.max(5, root.reach * 0.36)
        height: width
        radius: width / 2
        color: needle.color
    }
}
