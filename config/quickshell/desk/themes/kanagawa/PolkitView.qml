import QtQuick
import qs.services.polkit
import qs.widgets

// The password dialog as a print: its title beside a seal, what asks for the privilege, what
// polkit answers to a wrong password, and the answer written over a stroke of the brush, which
// turns red after a refusal.
Item {
    id: dialog

    readonly property var flow: Polkit.flow
    readonly property string complaint: flow?.supplementaryMessage || (flow?.failed ? "Mot de passe refusé." : "")

    // The sheet stands `pad` inside the dialog, which leaves room for its shadow.
    readonly property int pad: 10

    implicitWidth: 500
    implicitHeight: lines.y + lines.implicitHeight + 24 + pad

    Paper {
        anchors.fill: parent
        pad: dialog.pad
        margin: 7
        sky: 0.5
    }

    Column {
        id: lines
        x: dialog.pad + 36
        y: dialog.pad + 26
        width: parent.width - 2 * x
        spacing: 12

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 10

            Seal {
                anchors.verticalCenter: parent.verticalCenter
                size: 24
                character: "鍵"
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "Authentification"
                font.family: Theme.labelFont
                font.pixelSize: 17
                font.weight: Font.Bold
                font.letterSpacing: 3
                font.capitalization: Font.AllUppercase
                color: Theme.ink
            }
        }

        Text {
            width: parent.width
            visible: text !== ""
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            textFormat: Text.PlainText
            text: dialog.flow?.message ?? ""
            font.family: Theme.valueFont
            font.pixelSize: 15
            font.italic: true
            color: Theme.ink
        }

        Text {
            width: parent.width
            visible: text !== ""
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            textFormat: Text.PlainText
            text: dialog.complaint
            font.family: Theme.labelFont
            font.pixelSize: 14
            font.weight: Font.Bold
            color: Theme.seal
        }

        Item {
            width: parent.width
            height: 42

            Rectangle {
                y: parent.height - 3
                width: parent.width
                height: 2
                radius: 1
                color: dialog.complaint !== "" ? Theme.seal : Theme.indigo
                opacity: answer.text === "" ? 0.55 : 1
            }

            Text {
                x: answer.x + 4
                anchors.verticalCenter: answer.verticalCenter
                visible: answer.text === ""
                textFormat: Text.PlainText
                text: dialog.flow?.inputPrompt || "Mot de passe"
                font.family: Theme.labelFont
                font.pixelSize: 18
                font.italic: true
                color: Theme.faded(Theme.textDim, 0.7)
            }

            SecretInput {
                id: answer
                x: 6
                width: parent.width - 12
                anchors.verticalCenter: parent.verticalCenter
                font.family: Theme.labelFont
                font.pixelSize: 18
                color: Theme.ink
                selectionColor: Theme.pale
                selectedTextColor: Theme.ink
                cursorDelegate: Rectangle {
                    width: 2
                    color: Theme.seal
                }
            }
        }

        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: "Entrée  valider   ·   Échap  annuler"
            font.family: Theme.valueFont
            font.pixelSize: 12
            font.italic: true
            font.letterSpacing: 0.5
            color: Theme.textDim
        }
    }
}
