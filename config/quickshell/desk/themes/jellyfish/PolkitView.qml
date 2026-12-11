import QtQuick
import qs.services.polkit
import qs.widgets

// The password dialog as a housing of the suit, its title on a name tag: what asks for the
// privilege, what polkit answers to a wrong password, and the answer in a dark recess, where a
// jellyfish lights up once something is typed.
Item {
    id: dialog

    readonly property var flow: Polkit.flow
    readonly property string complaint: flow?.supplementaryMessage || (flow?.failed ? "Mot de passe refusé." : "")

    implicitWidth: 500
    implicitHeight: lines.y + lines.implicitHeight + 20

    Casing {
        anchors.fill: parent
        cut: 12
        hatches: 6
    }

    Column {
        id: lines
        x: 32
        y: 20
        width: parent.width - 2 * x
        spacing: 12

        NamePlate {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Authentification"
        }

        SpectrumBar {
            width: parent.width
            height: 2
        }

        Text {
            width: parent.width
            topPadding: 2
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            textFormat: Text.PlainText
            text: dialog.flow?.message ?? ""
            font.family: Theme.labelFont
            font.pixelSize: 15
            color: Theme.cream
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

        // The answer field: a dark recess outlined in cream, in red after a refusal.
        Rectangle {
            width: parent.width
            height: 44
            color: Theme.hollow
            border.width: 1
            border.color: Theme.faded(dialog.complaint !== "" ? Theme.alert : Theme.cream, answer.text === "" ? 0.4 : 0.8)

            Medusa {
                x: 12
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 2
                stage: answer.text === "" ? 1 : 3
                tones: answer.text === "" ? Theme.creamTones : Theme.spectrum
                opacity: answer.text === "" ? 0.7 : 1
            }

            Text {
                x: answer.x + 4
                anchors.verticalCenter: parent.verticalCenter
                visible: answer.text === ""
                textFormat: Text.PlainText
                text: dialog.flow?.inputPrompt || "Mot de passe"
                font.family: Theme.labelFont
                font.pixelSize: 15
                color: Theme.faded(Theme.textDim, 0.7)
            }

            SecretInput {
                id: answer
                x: 42
                width: parent.width - 58
                anchors.verticalCenter: parent.verticalCenter
                font.family: Theme.labelFont
                font.pixelSize: 16
                color: Theme.cream
                selectionColor: Theme.magenta
                selectedTextColor: Theme.cream
                cursorDelegate: Rectangle {
                    width: 2
                    color: Theme.green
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
            color: Theme.faded(Theme.textDim, 0.75)
        }
    }
}
