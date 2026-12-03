import QtQuick
import "Torii.js" as Torii

// A gauge as a snow stake with its name and reading beside it: the snow drifts up the post as
// `fraction` goes from 0 to 1, past the notches that mark the quarters. From `alertAbove` the
// snow and the reading turn red.
Item {
    id: root

    property string label
    property string value
    property real fraction: 0
    property real alertAbove: 0.85

    readonly property bool alerting: fraction >= alertAbove

    implicitWidth: heap.width + 2 + reading.implicitWidth
    implicitHeight: Theme.panelHeight

    // The stake stands on the lower edge of the beam and its roof rises to the top of it.
    Canvas {
        id: heap
        anchors.bottom: parent.bottom
        width: 26
        height: Theme.panelHeight + 2

        property real load: Math.min(Math.max(root.fraction, 0), 1)
        Behavior on load {
            NumberAnimation { duration: 600; easing.type: Easing.OutCubic }
        }
        onLoadChanged: requestPaint()

        property bool alerting: root.alerting
        onAlertingChanged: requestPaint()

        Connections {
            target: Theme
            function onPaletteChanged() {
                heap.requestPaint();
            }
        }

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            Torii.stake(ctx, width / 2, height - 2, load, {
                rise: 28,
                span: width,
                timber: Theme.iceShade,
                light: Theme.iceDeep,
                deep: Theme.timber,
                cap: Theme.snow,
                snow: alerting ? Theme.alert : Theme.snow,
                shade: alerting ? Theme.alertDeep : Theme.snowShade
            });
        }
    }

    Column {
        id: reading
        anchors.left: heap.right
        anchors.leftMargin: 2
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
