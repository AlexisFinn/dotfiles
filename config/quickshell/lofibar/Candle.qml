import QtQuick
import "Lofi.js" as Lofi

// A gauge as a candle, with its name and reading beside it: the candle burns down as
// `fraction` goes from 0 to 1, a faint ghost keeping its full height. From `alertAbove` the
// flame and the reading turn red.
Row {
    id: root

    property string label
    property string value
    property real fraction: 0
    property real alertAbove: 0.85

    readonly property bool alerting: fraction >= alertAbove

    spacing: 3

    Canvas {
        id: wax
        anchors.verticalCenter: parent.verticalCenter
        width: 30
        height: Theme.barHeight - 4

        property real burnt: Math.min(Math.max(root.fraction, 0), 1)
        Behavior on burnt {
            NumberAnimation { duration: 600; easing.type: Easing.OutCubic }
        }
        onBurntChanged: requestPaint()

        property bool alerting: root.alerting
        onAlertingChanged: requestPaint()

        Connections {
            target: Theme
            function onPaletteChanged() {
                wax.requestPaint();
            }
        }

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            Lofi.candle(ctx, width / 2, height - 6, 1 - burnt, {
                width: 9,
                full: 24,
                wax: Theme.wax,
                shade: Theme.waxShade,
                ghost: Theme.faded(Theme.dusk, 0.13),
                saucer: Theme.duskShade,
                wick: Theme.screen,
                flame: alerting ? Theme.alert : Theme.flame,
                flameCore: alerting ? Qt.lighter(Theme.alert, 1.35) : Theme.flameCore
            });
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
