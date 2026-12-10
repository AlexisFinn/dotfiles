import QtQuick
import qs.services.polkit
import qs.widgets
import "Rune.js" as Rune

// The password dialog as a slab under a glowing rune: what asks for the privilege, what polkit
// answers to a wrong password, and the answer in a hollow cut in the stone.
Item {
    id: dialog

    readonly property var flow: Polkit.flow
    readonly property string complaint: flow?.supplementaryMessage || (flow?.failed ? "Mot de passe refusé." : "")

    // The slab stands `pad` inside the dialog, which leaves room for its moss.
    readonly property int pad: 12
    readonly property real runeY: pad + 46

    implicitWidth: 500
    implicitHeight: lines.y + lines.implicitHeight + 22 + pad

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
            const pad = dialog.pad;
            const wide = width - 2 * pad;
            const tall = height - 2 * pad;
            const tones = Theme.stoneTones;
            const trace = () => Rune.stone(ctx, pad, pad, wide, tall, 7);
            ctx.globalAlpha = 0.45;
            ctx.save();
            ctx.translate(3, 5);
            trace();
            ctx.fillStyle = "black";
            ctx.fill();
            ctx.restore();
            ctx.globalAlpha = 0.98;
            Rune.hewn(ctx, trace, {
                base: tones.base,
                light: Theme.moonlit,
                deep: tones.deep
            }, 2.4);
            ctx.globalAlpha = 1;
            ctx.save();
            trace();
            ctx.clip();
            Rune.glow(ctx, width / 2, dialog.runeY, 150, Theme.runeDeep, 0.38);
            Rune.crack(ctx, [[pad + wide * 0.82, pad], [pad + wide * 0.8, pad + 16], [pad + wide * 0.83, pad + 30]], tones);
            ctx.restore();
            const top = () => pad + 0.8;
            Rune.moss(ctx, Rune.along(pad + wide * 0.08, pad + wide * 0.08 + 80, top), 6, 4, Theme.mossTones, 9);
            Rune.rune(ctx, width / 2, dialog.runeY, 19, 1, {
                turns: 1.85,
                start: 2.3,
                width: 3.4,
                groove: null,
                tones: Theme.runeTones,
                halo: 24
            });
        }
    }

    Column {
        id: lines
        x: dialog.pad + 34
        y: dialog.runeY + 30
        width: parent.width - 2 * x
        spacing: 12

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Authentification"
            font.family: Theme.labelFont
            font.pixelSize: 13
            font.weight: Font.DemiBold
            font.capitalization: Font.AllUppercase
            font.letterSpacing: 4
            color: Theme.runeCore
            opacity: 0.9
        }

        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            textFormat: Text.PlainText
            text: dialog.flow?.message ?? ""
            font.family: Theme.valueFont
            font.pixelSize: 15
            font.italic: true
            color: Theme.text
        }

        Text {
            width: parent.width
            visible: text !== ""
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            textFormat: Text.PlainText
            text: dialog.complaint
            font.family: Theme.labelFont
            font.pixelSize: 13
            color: Theme.alert
        }

        // The answer field: a hollow cut in the stone, its rim aglow once something is typed.
        Rectangle {
            width: parent.width
            height: 44
            radius: 7
            color: Theme.faded(Theme.stoneDeep, 0.78)
            border.width: 1
            border.color: Theme.faded(dialog.complaint !== "" ? Theme.alert : Theme.rune, answer.text === "" ? 0.3 : 0.75)

            Glyph {
                x: 12
                anchors.verticalCenter: parent.verticalCenter
                carved: false
                lit: 1
                opacity: answer.text === "" ? 0.6 : 1
            }

            Text {
                x: answer.x + 4
                anchors.verticalCenter: parent.verticalCenter
                visible: answer.text === ""
                textFormat: Text.PlainText
                text: dialog.flow?.inputPrompt || "Mot de passe"
                font.family: Theme.labelFont
                font.pixelSize: 15
                font.italic: true
                color: Theme.textDim
                opacity: 0.55
            }

            SecretInput {
                id: answer
                x: 38
                width: parent.width - 54
                anchors.verticalCenter: parent.verticalCenter
                font.family: Theme.labelFont
                font.pixelSize: 16
                color: Theme.text
                selectionColor: Theme.runeDeep
                selectedTextColor: "white"
                cursorDelegate: Rectangle {
                    width: 2
                    radius: 1
                    color: Theme.rune
                }
            }
        }

        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: "Entrée  valider   ·   Échap  annuler"
            font.family: Theme.labelFont
            font.pixelSize: 11
            font.letterSpacing: 0.5
            color: Theme.textDim
            opacity: 0.6
        }
    }
}
