import QtQuick
import qs.services.polkit
import qs.widgets

// The password dialog as a board under the snow, its title on a tablet: what asks for the
// privilege, what polkit answers to a wrong password, and the answer in a hollow edged with
// ice, where a bud opens once something is typed.
Item {
    id: dialog

    readonly property var flow: Polkit.flow
    readonly property string complaint: flow?.supplementaryMessage || (flow?.failed ? "Mot de passe refusé." : "")

    implicitWidth: 500
    implicitHeight: board.y + board.height + 8

    Board {
        id: board
        x: 10
        y: rise + 3
        width: parent.width - 2 * x
        height: lines.y + lines.implicitHeight + 20
        seed: 3
        depth: 7
        tone: Theme.pane

        Column {
            id: lines
            x: 32
            y: 22
            width: parent.width - 2 * x
            spacing: 12

            Tablet {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "Authentification"
            }

            Text {
                width: parent.width
                topPadding: 2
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

            // The answer field: a hollow edged with ice, in red after a refusal.
            Rectangle {
                width: parent.width
                height: 44
                radius: 4
                color: Theme.faded(Theme.ice, 0.06)
                border.width: 1
                border.color: Theme.faded(dialog.complaint !== "" ? Theme.alert : Theme.ice, answer.text === "" ? 0.3 : 0.6)

                Blossom {
                    x: 12
                    anchors.verticalCenter: parent.verticalCenter
                    stage: answer.text === "" ? 1 : 2
                    seed: 4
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
                    x: 40
                    width: parent.width - 56
                    anchors.verticalCenter: parent.verticalCenter
                    font.family: Theme.labelFont
                    font.pixelSize: 16
                    color: Theme.text
                    selectionColor: Theme.crimsonDeep
                    selectedTextColor: Theme.snow
                    cursorDelegate: Rectangle {
                        width: 2
                        radius: 1
                        color: Theme.crimson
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
}
