import QtQuick
import "Shards.js" as Shards

// One workspace: a tooth that hangs from the top of the plate, beside its name. An empty one
// is a short dark shard and an occupied one a white tooth; the one displayed on this screen
// is ringed in turquoise, and stands on a large turquoise facet when it has the focus too. An
// urgent one is red and pulses.
// `shown`: displayed on this screen. `lit`: displayed on any screen. `focused`: has the focus.
Item {
    id: root

    property string label
    property bool shown: false
    property bool lit: false
    property bool focused: false
    property bool occupied: false
    property bool urgent: false

    // What the tooth looks like, which is all the drawing depends on.
    readonly property string look: urgent ? "urgent" : shown && focused ? "focused" : shown ? "shown" : occupied || lit ? "occupied" : "empty"

    implicitWidth: name.implicitWidth + 30
    implicitHeight: Theme.panelHeight

    Canvas {
        id: drawing
        anchors.fill: parent
        opacity: root.urgent ? pulse : 1

        property real pulse: 1
        SequentialAnimation on pulse {
            running: root.urgent
            loops: Animation.Infinite
            NumberAnimation { to: 0.35; duration: 700; easing.type: Easing.InOutSine }
            NumberAnimation { to: 1; duration: 700; easing.type: Easing.InOutSine }
        }

        Connections {
            target: root
            function onLookChanged() {
                drawing.requestPaint();
            }
            function onWidthChanged() {
                drawing.requestPaint();
            }
        }

        Connections {
            target: Theme
            function onPaletteChanged() {
                drawing.requestPaint();
            }
        }

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            const look = root.look;
            if (look === "focused") {
                Shards.facet(ctx, [1, 2, width - 1, 2, width - 9, height - 2, 7, height - 2], Theme.eye, null);
                Shards.facet(ctx, [width - 1, 2, width - 9, height - 2, width - 17, 2], Theme.teal, null);
                Shards.facet(ctx, [1, 2, 7, height - 2, 5, 2], Theme.eyePale, null);
            }
            const empty = look === "empty";
            const light = look === "urgent" ? Theme.coral : empty ? Theme.tealMid : Theme.bone;
            const shade = look === "urgent" ? Theme.red : empty ? Theme.tealDeep : Theme.boneShade;
            Shards.tooth(ctx, 13, 2, 11, empty ? 9 : 21, 1.5, 0.42, light, shade, look === "focused" ? Theme.joint : null);
            if (look === "shown") {
                ctx.beginPath();
                ctx.moveTo(5.5, 0.5);
                ctx.lineTo(20.5, 0.5);
                ctx.lineTo(15, 26.5);
                ctx.closePath();
                ctx.strokeStyle = Theme.teal;
                ctx.lineWidth = 1.2;
                ctx.stroke();
            }
        }
    }

    Text {
        id: name
        x: 23
        anchors.verticalCenter: parent.verticalCenter
        text: root.label
        font.family: Theme.titleFont
        font.pixelSize: 12
        font.weight: root.shown ? Font.Bold : Font.DemiBold
        color: root.urgent ? Theme.salmon : root.shown && root.focused ? Theme.petrolDeep : root.shown ? Theme.eye : root.occupied || root.lit ? Theme.text : Theme.faded(Theme.textDim, 0.75)
    }
}
