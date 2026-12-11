import QtQuick

// A gauge: its name, a porthole where the sea stands as high as the reading, and the reading.
// From `alertAbove` up the water turns red. The level moves by twelfths, so that the porthole
// is drawn again only when it shows.
Row {
    id: root

    property string label
    property real fraction: 0
    property real alertAbove: 2
    property string value

    readonly property int level: Math.round(Math.max(0, Math.min(1, fraction)) * 12)
    readonly property bool alert: fraction >= alertAbove

    spacing: 5

    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: root.label
        font.family: Theme.labelFont
        font.pixelSize: 12
        font.italic: true
        color: Theme.textDim
    }

    Canvas {
        id: porthole
        anchors.verticalCenter: parent.verticalCenter
        width: 20
        height: 20

        readonly property string look: [root.level, root.alert].join()
        onLookChanged: requestPaint()

        Connections {
            target: Theme
            function onPaletteChanged() {
                porthole.requestPaint();
            }
        }

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            const r = width / 2 - 1.5;
            const surface = height - 2 - (root.level / 12) * (height - 4);
            ctx.beginPath();
            ctx.arc(width / 2, height / 2, r, 0, 2 * Math.PI);
            ctx.fillStyle = Theme.foam;
            ctx.fill();
            ctx.save();
            ctx.clip();
            ctx.beginPath();
            ctx.moveTo(0, height);
            ctx.lineTo(0, surface);
            ctx.bezierCurveTo(width * 0.3, surface - 3, width * 0.6, surface + 3, width, surface - 1);
            ctx.lineTo(width, height);
            ctx.closePath();
            ctx.fillStyle = root.alert ? Theme.seal : Theme.indigo;
            ctx.fill();
            ctx.restore();
            ctx.beginPath();
            ctx.arc(width / 2, height / 2, r, 0, 2 * Math.PI);
            ctx.lineWidth = 1.5;
            ctx.strokeStyle = Theme.ink;
            ctx.stroke();
        }
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        // Wide enough for any reading, so that the pane keeps its width.
        width: 36
        text: root.value
        font.family: Theme.valueFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.alert ? Theme.seal : Theme.ink
    }
}
