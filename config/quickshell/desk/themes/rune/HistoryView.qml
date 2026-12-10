import QtQuick
import Quickshell.Widgets
import qs.core
import qs.services.notifications
import "Rune.js" as Rune

// The history of notifications as a tall standing stone under its glowing rune, with the closed
// notifications carved in its face from the newest down, a vein of light between them.
Item {
    id: stone

    // The stone stands `pad` inside the panel, which leaves room for its moss.
    readonly property int pad: 12
    readonly property real runeY: pad + 54

    implicitWidth: 440

    Canvas {
        id: face
        anchors.fill: parent

        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()

        Connections {
            target: Theme
            function onPaletteChanged() {
                face.requestPaint();
            }
        }

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            const pad = stone.pad;
            const wide = width - 2 * pad;
            const tall = height - 2 * pad;
            const tones = Theme.stoneTones;
            const trace = () => Rune.stone(ctx, pad, pad, wide, tall, 5);
            ctx.globalAlpha = 0.4;
            ctx.save();
            ctx.translate(3, 4);
            trace();
            ctx.fillStyle = "black";
            ctx.fill();
            ctx.restore();
            ctx.globalAlpha = 0.97;
            Rune.hewn(ctx, trace, {
                base: tones.base,
                light: Theme.moonlit,
                deep: tones.deep
            }, 2.6);
            ctx.globalAlpha = 1;
            ctx.save();
            trace();
            ctx.clip();
            Rune.glow(ctx, width / 2, stone.runeY, 170, Theme.runeDeep, 0.36);
            for (let index = 0; index < 60; index++) {
                const x = pad + wide * Rune.noise(index * 1.3 + 2);
                const y = pad + tall * Rune.noise(index * 2.9 + 5);
                Rune.dab(ctx, x, y, 2 + 3 * Rune.noise(index), 1.2 + 1.4 * Rune.noise(index + 3), Rune.noise(index + 7) * 3, Theme.faded(index % 3 ? tones.deep : tones.light, 0.18));
            }
            Rune.crack(ctx, [[pad + wide * 0.16, pad], [pad + wide * 0.18, pad + 20], [pad + wide * 0.15, pad + 38], [pad + wide * 0.17, pad + 60]], tones);
            Rune.crack(ctx, [[pad + wide, pad + tall * 0.6], [pad + wide - 14, pad + tall * 0.62], [pad + wide - 20, pad + tall * 0.66]], tones);
            ctx.restore();
            const top = () => pad + 0.8;
            Rune.moss(ctx, Rune.along(pad + wide * 0.06, pad + wide * 0.06 + 96, top), 7, 3, Theme.mossTones, 12);
            Rune.moss(ctx, Rune.along(pad + wide * 0.66, pad + wide * 0.66 + 70, top), 5.5, 11, Theme.mossTones, 8);
            Rune.rune(ctx, width / 2, stone.runeY, 21, 1, {
                turns: 1.85,
                start: 2.3,
                width: 3.6,
                groove: null,
                tones: Theme.runeTones,
                halo: 28
            });
        }
    }

    Text {
        id: title
        anchors.horizontalCenter: parent.horizontalCenter
        y: stone.runeY + 34
        text: "Notifications"
        font.family: Theme.labelFont
        font.pixelSize: 13
        font.weight: Font.DemiBold
        font.capitalization: Font.AllUppercase
        font.letterSpacing: 4
        color: Theme.runeCore
        opacity: 0.9
    }

    Text {
        anchors.centerIn: parent
        visible: Notifications.history.length === 0
        text: "La clairière est calme"
        font.family: Theme.valueFont
        font.pixelSize: 15
        font.italic: true
        color: Theme.textDim
    }

    ListView {
        id: list
        x: stone.pad + 26
        y: title.y + title.height + 16
        width: parent.width - 2 * x
        height: clear.y - 10 - y
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: Notifications.history

        delegate: Item {
            id: entry

            required property var modelData
            required property int index
            readonly property var tones: modelData.critical ? Theme.alertTones : Theme.runeTones

            width: list.width
            height: lines.implicitHeight + 20

            // A vein of light under each entry, dying out towards both ends.
            Rectangle {
                y: parent.height - 1
                width: parent.width
                height: 1
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: Theme.faded(Theme.rune, 0) }
                    GradientStop { position: 0.5; color: Theme.faded(Theme.rune, 0.3) }
                    GradientStop { position: 1; color: Theme.faded(Theme.rune, 0) }
                }
            }

            IconImage {
                id: picture
                y: 12
                implicitSize: 24
                visible: entry.modelData.icon !== ""
                source: entry.modelData.icon
            }

            Glyph {
                x: 2
                y: 13
                visible: !picture.visible
                carved: false
                lit: 1
                tones: entry.tones
            }

            Column {
                id: lines
                x: 36
                y: 9
                width: parent.width - x
                spacing: 1

                Text {
                    width: parent.width
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                    text: entry.modelData.summary
                    font.family: Theme.labelFont
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                    color: entry.modelData.critical ? entry.tones.core : Theme.text
                }

                Text {
                    width: parent.width
                    visible: text !== ""
                    wrapMode: Text.Wrap
                    maximumLineCount: 3
                    elide: Text.ElideRight
                    textFormat: Text.StyledText
                    text: entry.modelData.body
                    font.family: Theme.valueFont
                    font.pixelSize: 13
                    font.italic: true
                    color: Theme.textDim
                }

                Text {
                    text: entry.modelData.app + "   ·   " + Clock.locale.toString(new Date(entry.modelData.time), "ddd HH:mm")
                    font.family: Theme.labelFont
                    font.pixelSize: 10
                    font.letterSpacing: 0.6
                    color: Theme.textDim
                    opacity: 0.65
                }
            }
        }
    }

    Text {
        id: clear
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height - stone.pad - height - 14
        visible: Notifications.history.length > 0
        text: "tout effacer"
        font.family: Theme.labelFont
        font.pixelSize: 11
        font.capitalization: Font.AllUppercase
        font.letterSpacing: 2.5
        color: Theme.rune

        MouseArea {
            anchors.fill: parent
            anchors.margins: -8
            onClicked: Notifications.clearHistory()
        }
    }
}
