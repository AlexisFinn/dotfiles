import QtQuick
import qs.services.polkit
import qs.widgets

// The password dialog as a lookout cabin, its title on the board under the eaves: what asks
// for the privilege, what polkit answers to a wrong password, and the answer in a window that
// lights up once something is typed.
Item {
    id: dialog

    readonly property var flow: Polkit.flow
    readonly property string complaint: flow?.supplementaryMessage || (flow?.failed ? "Mot de passe refusé." : "")

    implicitWidth: 500
    implicitHeight: cabin.bodyTop + lines.implicitHeight + 34 + cabin.country

    Cabin {
        id: cabin
        anchors.fill: parent
        title: "Authentification"
        seed: 4
        country: 24
    }

    Column {
        id: lines
        x: cabin.inset + 30
        y: cabin.bodyTop + 18
        width: parent.width - 2 * x
        spacing: 12

        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            textFormat: Text.PlainText
            text: dialog.flow?.message ?? ""
            font.family: Theme.labelFont
            font.pixelSize: 14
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
            font.pixelSize: 12
            font.weight: Font.DemiBold
            color: Theme.ember
        }

        // The answer field: a window, edged in ember after a refusal.
        Rectangle {
            width: parent.width
            height: 44
            radius: 2
            color: answer.text === "" ? Theme.night : Theme.lamplit
            border.width: 2
            border.color: dialog.complaint !== "" ? Theme.ember : answer.text === "" ? Theme.glowDeep : Theme.glow

            Text {
                x: answer.x + 4
                anchors.verticalCenter: parent.verticalCenter
                visible: answer.text === ""
                textFormat: Text.PlainText
                text: dialog.flow?.inputPrompt || "Mot de passe"
                font.family: Theme.labelFont
                font.pixelSize: 15
                color: Theme.faded(Theme.textDim, 0.75)
            }

            SecretInput {
                id: answer
                x: 18
                width: parent.width - 36
                anchors.verticalCenter: parent.verticalCenter
                font.family: Theme.labelFont
                font.pixelSize: 16
                color: Theme.glowPale
                selectionColor: Theme.glow
                selectedTextColor: Theme.night
                cursorDelegate: Rectangle {
                    width: 2
                    color: Theme.glow
                }
            }
        }

        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: "Entrée  valider   ·   Échap  annuler"
            font.family: Theme.labelFont
            font.pixelSize: 10
            font.weight: Font.Medium
            font.letterSpacing: 0.8
            color: Theme.textDim
        }
    }
}
