import QtQuick
import qs.services.polkit
import qs.widgets

// The password dialog as the ace of hearts: its title between the star and the tear, what
// asks for the privilege, what polkit answers to a wrong password, and the answer in a slot
// edged with ink, which turns red after a refusal.
Item {
    id: dialog

    readonly property var flow: Polkit.flow
    readonly property string complaint: flow?.supplementaryMessage || (flow?.failed ? "Mot de passe refusé." : "")

    // The card stands `pad` inside the dialog, which leaves room for its shadow.
    readonly property int pad: 10

    implicitWidth: 520
    implicitHeight: lines.y + lines.implicitHeight + 34 + pad

    Card {
        anchors.fill: parent
        anchors.margins: dialog.pad
        suit: 1
        indexSize: 22
        lift: 6
    }

    Column {
        id: lines
        x: dialog.pad + 56
        y: dialog.pad + 28
        width: parent.width - 2 * x
        spacing: 14

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 12

            Star {
                anchors.verticalCenter: parent.verticalCenter
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "Authentification"
                font.family: Theme.labelFont
                font.pixelSize: 15
                font.weight: Font.Bold
                font.letterSpacing: 3
                font.capitalization: Font.AllUppercase
                color: Theme.ink
            }

            Tear {
                anchors.verticalCenter: parent.verticalCenter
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
            font.pixelSize: 13
            font.weight: Font.Bold
            color: Theme.red
        }

        Rectangle {
            width: parent.width
            height: 46
            radius: height / 2
            color: Theme.faded(Theme.cardShade, 0.35)
            border.width: 1.5
            border.color: dialog.complaint !== "" ? Theme.red : answer.text === "" ? Theme.faded(Theme.ink, 0.35) : Theme.gumDeep

            Text {
                x: answer.x + 4
                anchors.verticalCenter: answer.verticalCenter
                visible: answer.text === ""
                textFormat: Text.PlainText
                text: dialog.flow?.inputPrompt || "Mot de passe"
                font: answer.font
                color: Theme.faded(Theme.inkDim, 0.75)
            }

            SecretInput {
                id: answer
                x: 24
                width: parent.width - 48
                anchors.verticalCenter: parent.verticalCenter
                font.family: Theme.labelFont
                font.pixelSize: 16
                font.weight: Font.Medium
                color: Theme.ink
                selectionColor: Theme.gum
                selectedTextColor: Theme.ink
                cursorDelegate: Rectangle {
                    width: 2
                    radius: 1
                    color: Theme.gumDeep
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
            color: Theme.inkDim
        }
    }
}
