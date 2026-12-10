import QtQuick
import "Rune.js" as Rune

// A gauge as a rune carved in the slab, with its name and reading beside it: light runs along
// the swirl from its heart as `fraction` goes from 0 to 1, a spark at its head. From
// `alertAbove` the light and the reading turn red.
Item {
    id: root

    property string label
    property string value
    property real fraction: 0
    property real alertAbove: 0.85

    readonly property bool alerting: fraction >= alertAbove

    implicitWidth: swirl.width + 3 + reading.implicitWidth
    implicitHeight: Theme.panelHeight

    Canvas {
        id: swirl
        anchors.verticalCenter: parent.verticalCenter
        width: 32
        height: 32

        // Quantised so that the swirl is repainted only when its light moves visibly.
        readonly property real load: Math.round(Math.min(Math.max(root.fraction, 0), 1) * 48) / 48
        onLoadChanged: requestPaint()

        property bool alerting: root.alerting
        onAlertingChanged: requestPaint()

        Connections {
            target: Theme
            function onPaletteChanged() {
                swirl.requestPaint();
            }
        }

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            const tones = alerting ? Theme.alertTones : Theme.runeTones;
            const centre = width / 2;
            const reach = 12.5;
            const turns = 2.3;
            const start = 2.2;
            // The length of a swirl grows as the square of the way along it.
            const lit = Math.sqrt(load);
            Rune.rune(ctx, centre, centre, reach, lit, {
                turns,
                start,
                width: 2,
                groove: Theme.faded(Theme.stoneDeep, 0.95),
                edge: Theme.faded(Theme.stoneLight, 0.38),
                tones,
                halo: 0
            });
            const [x, y] = Rune.swirlEnd(centre, centre, reach, turns, start, lit);
            Rune.firefly(ctx, x, y, 2.6, tones);
        }
    }

    Column {
        id: reading
        anchors.left: swirl.right
        anchors.leftMargin: 3
        anchors.verticalCenter: parent.verticalCenter
        spacing: -3

        Text {
            text: root.label
            font.family: Theme.labelFont
            font.pixelSize: 11
            color: Theme.textDim
        }

        Text {
            text: root.value
            font.family: Theme.valueFont
            font.pixelSize: 14
            color: root.alerting ? Theme.alert : Theme.text
        }
    }
}
