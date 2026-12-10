import QtQuick
import Quickshell.Services.Notifications
import Quickshell.Widgets
import qs.services.notifications
import "Rune.js" as Rune

// A notification as a slab of hewn stone, mossy on top: the picture of its sender or a lit
// rune, the name of the sender carved small, its title and its text. A critical one is ringed
// and lit in red.
Item {
    id: card

    // The notification to show; null until the surface hands it over.
    property var notification: null

    readonly property bool critical: notification?.urgency === NotificationUrgency.Critical
    readonly property var tones: critical ? Theme.alertTones : Theme.runeTones
    readonly property string picture: notification ? Notifications.picture(notification) : ""

    // The slab stands `pad` inside the card, which leaves room for its moss and its halo.
    readonly property int pad: 10

    implicitWidth: 420
    implicitHeight: Math.max(texts.implicitHeight, 38) + 26 + 2 * pad

    Canvas {
        id: face
        anchors.fill: parent

        readonly property string look: [card.critical, width, height].join()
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
            const pad = card.pad;
            const wide = width - 2 * pad;
            const tall = height - 2 * pad;
            const seed = ((card.notification?.id ?? 1) % 13) + 2;
            const trace = () => Rune.stone(ctx, pad, pad, wide, tall, seed);
            const tones = card.tones;
            if (card.critical) {
                ctx.lineJoin = "round";
                for (const [reach, strength] of [[10, 0.1], [6, 0.16], [3, 0.24]]) {
                    trace();
                    ctx.lineWidth = reach;
                    ctx.strokeStyle = Theme.faded(tones.mid, strength);
                    ctx.stroke();
                }
            }
            ctx.globalAlpha = 0.35;
            ctx.save();
            ctx.translate(2, 3);
            trace();
            ctx.fillStyle = "black";
            ctx.fill();
            ctx.restore();
            ctx.globalAlpha = 0.96;
            Rune.hewn(ctx, trace, Theme.stoneTones, 1.8);
            ctx.globalAlpha = 1;
            ctx.save();
            trace();
            ctx.clip();
            // The light of the rune washes over the left of the slab.
            Rune.glow(ctx, pad + 34, pad + tall / 2, 150, tones.deep, 0.42);
            const at = pad + wide * (0.58 + 0.2 * Rune.noise(seed));
            Rune.crack(ctx, [[at, pad], [at + 5, pad + 8], [at + 2, pad + 14], [at + 8, pad + 22]], Theme.stoneTones);
            ctx.restore();
            if (card.critical) {
                trace();
                ctx.lineWidth = 1.2;
                ctx.strokeStyle = Theme.faded(tones.mid, 0.85);
                ctx.stroke();
            }
            const top = () => pad + 0.6;
            Rune.moss(ctx, Rune.along(pad + wide * 0.07, pad + wide * 0.07 + 54, top), 4.4, seed, Theme.mossTones, 5);
            Rune.moss(ctx, Rune.along(pad + wide * 0.7, pad + wide * 0.7 + 34, top), 3.4, seed + 5, Theme.mossTones, 3);
        }
    }

    Glyph {
        x: card.pad + 16
        y: card.pad + 17
        width: 34
        height: 34
        visible: card.picture === ""
        carved: false
        lit: 1
        stroke: 2.4
        turns: 1.8
        halo: 9
        tones: card.tones
    }

    IconImage {
        x: card.pad + 16
        y: card.pad + 15
        implicitSize: 36
        visible: card.picture !== ""
        source: card.picture
    }

    Column {
        id: texts
        x: card.pad + 66
        y: card.pad + 13
        width: parent.width - x - card.pad - 18
        spacing: 2

        Text {
            width: parent.width
            elide: Text.ElideRight
            textFormat: Text.PlainText
            text: card.notification?.appName ?? ""
            visible: text !== ""
            font.family: Theme.labelFont
            font.pixelSize: 10
            font.capitalization: Font.AllUppercase
            font.letterSpacing: 2.4
            color: card.tones.core
            opacity: 0.75
        }

        Text {
            width: parent.width
            elide: Text.ElideRight
            textFormat: Text.PlainText
            text: card.notification?.summary ?? ""
            font.family: Theme.labelFont
            font.pixelSize: 15
            font.weight: Font.DemiBold
            color: card.critical ? card.tones.core : "white"
        }

        Text {
            width: parent.width
            visible: text !== ""
            wrapMode: Text.Wrap
            maximumLineCount: 4
            elide: Text.ElideRight
            textFormat: Text.StyledText
            text: card.notification?.body ?? ""
            font.family: Theme.valueFont
            font.pixelSize: 14
            font.italic: true
            color: Theme.text
            opacity: 0.86
        }
    }
}
