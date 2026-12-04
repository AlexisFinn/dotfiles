import QtQuick
import "Rune.js" as Rune

// One workspace: a paving stone of the path, with a rune carved beside its name. An empty one
// is half sunk in the dark, an occupied one stands out; the rune of a workspace on display is
// aglow, and the whole stone of the one that has the focus is lit and ringed with light.
// `shown`: displayed on this screen. `lit`: displayed on any screen. `focused`: has the focus.
Item {
    id: root

    property string label
    property bool shown: false
    property bool lit: false
    property bool focused: false
    property bool occupied: false
    property bool urgent: false
    property real seed: 1

    readonly property bool live: (shown && focused) || urgent
    readonly property var tones: urgent ? Theme.alertTones : Theme.runeTones

    implicitWidth: content.implicitWidth + 15
    implicitHeight: 27

    opacity: urgent ? pulse : 1
    property real pulse: 1
    SequentialAnimation on pulse {
        running: root.urgent
        loops: Animation.Infinite
        NumberAnimation { to: 0.45; duration: 700; easing.type: Easing.InOutSine }
        NumberAnimation { to: 1; duration: 700; easing.type: Easing.InOutSine }
    }

    Canvas {
        id: face
        readonly property int pad: 8
        x: -pad
        y: -pad
        width: parent.width + 2 * pad
        height: parent.height + 2 * pad

        readonly property string look: [root.shown, root.lit, root.focused, root.occupied, root.urgent, root.width].join()
        onLookChanged: requestPaint()

        Connections {
            target: Theme
            function onPaletteChanged() {
                face.requestPaint();
            }
        }

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            const trace = () => Rune.stone(ctx, pad, pad, root.width, root.height, root.seed);
            const tones = root.tones;
            if (root.live) {
                ctx.lineJoin = "round";
                for (const [reach, strength] of [[11, 0.1], [7, 0.16], [4, 0.24]]) {
                    trace();
                    ctx.lineWidth = reach;
                    ctx.strokeStyle = Theme.faded(tones.mid, strength);
                    ctx.stroke();
                }
            }
            ctx.globalAlpha = root.occupied || root.lit || root.urgent ? 0.95 : 0.5;
            Rune.hewn(ctx, trace, Theme.stoneTones, 1.5);
            ctx.globalAlpha = 1;
            if (root.live) {
                ctx.save();
                trace();
                ctx.clip();
                Rune.glow(ctx, pad + 12, pad + root.height * 0.55, root.width * 0.95, tones.mid, 0.5);
                ctx.restore();
            }
            if (root.shown || root.urgent) {
                trace();
                ctx.lineWidth = 1.2;
                ctx.strokeStyle = Theme.faded(tones.mid, root.live ? 0.95 : 0.55);
                ctx.stroke();
            }
            // A cushion of moss on the top of the stone, never twice at the same place.
            const from = pad + 5 + (root.width - 24) * Rune.noise(root.seed * 3.1);
            Rune.moss(ctx, Rune.along(from, from + 9 + 6 * Rune.noise(root.seed * 5.3), () => pad + 0.8), 3, root.seed, Theme.mossTones, 0);
        }
    }

    Row {
        id: content
        anchors.centerIn: parent
        spacing: 1

        Glyph {
            anchors.verticalCenter: parent.verticalCenter
            lit: root.lit || root.urgent ? 1 : 0
            tones: root.tones
            halo: root.live ? 5 : root.shown ? 2 : 0
            opacity: root.shown || root.urgent ? 1 : root.lit ? 0.5 : root.occupied ? 1 : 0.5
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            rightPadding: 3
            text: root.label
            font.family: Theme.labelFont
            font.pixelSize: 13
            font.weight: root.shown ? Font.Bold : Font.Medium
            color: root.live ? "white" : root.shown ? tones.core : root.occupied ? Theme.text : Theme.faded(Theme.textDim, 0.6)
        }
    }
}
