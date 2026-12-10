import QtQuick
import qs.services.osd
import "Lofi.js" as Lofi

// The on-screen display as a small pane: the name of the device over its level, and a string
// of ten bulbs lit as far as the level. A muted device leaves them all unlit and its reading
// red; a boosted one burns its last bulb red.
Item {
    id: view

    readonly property int count: 10
    // At least one bulb is lit as long as the device gives any sound.
    readonly property int lit: Osd.muted || Osd.level <= 0 ? 0 : Math.min(Math.max(Math.round(Osd.level * count), 1), count)
    readonly property bool boosted: !Osd.muted && Osd.level > 1.005

    implicitWidth: pane.width + 16
    implicitHeight: pane.height + 16

    Panel {
        id: pane
        anchors.centerIn: parent
        padding: 18

        Column {
            anchors.verticalCenter: parent.verticalCenter
            // Wide enough for any reading, so that the pane keeps its width.
            width: 56
            spacing: -2

            Text {
                text: Osd.kind === "microphone" ? "micro" : "volume"
                font.family: Theme.labelFont
                font.pixelSize: 11
                font.weight: Font.Medium
                color: Theme.textDim
            }

            Text {
                text: Osd.muted ? "coupé" : Math.round(Osd.level * 100) + " %"
                font.family: Theme.valueFont
                font.pixelSize: 14
                color: Osd.muted || view.boosted ? Theme.alert : Theme.text
            }
        }

        Canvas {
            id: string
            width: 200
            height: parent.height

            readonly property string look: [view.lit, view.boosted].join()
            onLookChanged: requestPaint()

            Connections {
                target: Theme
                function onPaletteChanged() {
                    string.requestPaint();
                }
            }

            onPaint: {
                const ctx = getContext("2d");
                ctx.reset();
                Lofi.meter(ctx, 0, width, height / 2, view.count, view.lit, view.boosted, {
                    amplitude: 3,
                    radius: 4.4,
                    wire: Theme.wire,
                    color: Theme.glow,
                    deep: Theme.glowDeep,
                    unlit: Theme.unlit,
                    unlitDeep: Theme.unlitDeep,
                    over: Theme.alert,
                    overDeep: Theme.alertDeep
                });
            }
        }
    }
}
