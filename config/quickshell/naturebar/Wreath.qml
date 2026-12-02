import QtQuick
import "Vine.js" as Vine

// A gauge grown as a wreath, with its name and reading beside it: the vine climbs round a faint
// ring as `fraction` goes from 0 to 1, a bud at its tip. From `alertAbove` the bud opens into a
// red flower and the reading takes its colour.
Row {
    id: root

    property string label
    property string value
    property real fraction: 0
    property real alertAbove: 0.85
    property int diameter: 36

    readonly property bool alerting: fraction >= alertAbove

    // The ring is open at the bottom, where the vine takes root.
    readonly property real gap: 50 * Math.PI / 180

    spacing: 6

    Canvas {
        id: ring
        anchors.verticalCenter: parent.verticalCenter
        width: root.diameter
        height: root.diameter

        property real grown: Math.min(Math.max(root.fraction, 0), 1)
        Behavior on grown {
            NumberAnimation { duration: 600; easing.type: Easing.OutCubic }
        }
        onGrownChanged: requestPaint()

        property bool alerting: root.alerting
        onAlertingChanged: requestPaint()

        Connections {
            target: Theme
            function onPaletteChanged() {
                ring.requestPaint();
            }
        }

        onPaint: {
            const ctx = getContext("2d");
            const centre = width / 2;
            const radius = centre - 6;
            const start = Math.PI / 2 + root.gap / 2;
            const sweep = 2 * Math.PI - root.gap;
            const path = Vine.arcPath(centre, centre, radius, start, sweep);
            ctx.reset();

            ctx.beginPath();
            ctx.arc(centre, centre, radius, start, start + sweep);
            ctx.lineWidth = 1;
            ctx.strokeStyle = Theme.faded(Theme.leaf, 0.3);
            ctx.stroke();
            for (let i = 0; i <= 4; i++) {
                const p = path.at(path.length * i / 4);
                ctx.beginPath();
                ctx.arc(p.x, p.y, 1, 0, 2 * Math.PI);
                ctx.fillStyle = Theme.faded(Theme.leaf, 0.4);
                ctx.fill();
            }

            const reach = Math.max(path.length * grown, 2);
            Vine.vine(ctx, path, {
                to: reach,
                wave: Vine.fittedWave(path.length, 15),
                amplitude: 0.8,
                leafLength: 8.5,
                leafWidth: 1.8,
                weight: 0.9,
                pale: Theme.stem,
                mid: Theme.stemDeep,
                light: Theme.leaf,
                dark: Theme.leafDeep,
                deep: Theme.leafShade
            });
            const tip = path.at(reach);
            if (alerting)
                Vine.blossom(ctx, tip.x, tip.y, 5, Theme.alert, Theme.alertDeep, Theme.heart, grown * 6);
            else
                Vine.bud(ctx, tip.x, tip.y, 1.8, Theme.petal);
        }
    }

    Column {
        anchors.verticalCenter: parent.verticalCenter
        spacing: -2

        Text {
            text: root.label
            font.family: Theme.labelFont
            font.pixelSize: 11
            font.weight: Font.Medium
            color: Theme.textDim
        }

        Text {
            text: root.value
            font.family: Theme.valueFont
            font.pixelSize: 13
            color: root.alerting ? Theme.alert : Theme.text
        }
    }
}
