import QtQuick
import qs.services.polkit
import qs.widgets

// The password dialog as a cartouche of the chart, with the cat on its top edge: what asks for
// the privilege, what polkit answers to a wrong password, and the answer in a hollow ruled in
// gold. The cat shuts its eyes while something is typed.
Item {
    id: dialog

    readonly property var flow: Polkit.flow
    readonly property string complaint: flow?.supplementaryMessage || (flow?.failed ? "Mot de passe refusé." : "")

    implicitWidth: 500
    implicitHeight: plate.y + plate.height + 6

    Plate {
        id: plate
        x: 6
        y: 66
        width: parent.width - 2 * x
        height: lines.y + lines.implicitHeight + 20
        tone: Theme.sheet

        Column {
            id: lines
            x: 32
            y: 22
            width: parent.width - 2 * x
            spacing: 12

            Legend {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "Authentification"
            }

            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                textFormat: Text.PlainText
                text: dialog.flow?.message ?? ""
                font.family: Theme.font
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
                font.family: Theme.font
                font.pixelSize: 13
                color: Theme.alert
            }

            // The answer field: a hollow ruled in gold, in red after a refusal.
            Rectangle {
                width: parent.width
                height: 44
                radius: 2
                color: Theme.faded(Theme.nightDeep, 0.55)
                border.width: 1
                border.color: Theme.faded(dialog.complaint !== "" ? Theme.alert : Theme.gold, answer.text === "" ? 0.4 : 0.8)

                Star {
                    x: 14
                    anchors.verticalCenter: parent.verticalCenter
                    width: 13
                    turn: 0.2
                    tone: answer.text === "" ? Theme.goldDeep : Theme.goldPale
                }

                Text {
                    x: answer.x + 3
                    anchors.verticalCenter: parent.verticalCenter
                    visible: answer.text === ""
                    textFormat: Text.PlainText
                    text: dialog.flow?.inputPrompt || "Mot de passe"
                    font.family: Theme.font
                    font.pixelSize: 15
                    font.weight: Font.Light
                    color: Theme.faded(Theme.textDim, 0.75)
                }

                SecretInput {
                    id: answer
                    x: 40
                    width: parent.width - 56
                    anchors.verticalCenter: parent.verticalCenter
                    font.family: Theme.font
                    font.pixelSize: 16
                    color: Theme.text
                    selectionColor: Theme.goldDeep
                    selectedTextColor: Theme.ivory
                    cursorDelegate: Rectangle {
                        width: 1.5
                        color: Theme.goldPale
                    }
                }
            }

            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: "Entrée  valider   ·   Échap  annuler"
                font.family: Theme.font
                font.pixelSize: 10
                font.capitalization: Font.AllUppercase
                font.letterSpacing: 1.6
                color: Theme.faded(Theme.textDim, 0.75)
            }
        }
    }

    // The cat sits on the top edge of the cartouche.
    Item {
        x: plate.x + plate.width - 96 - width / 2
        y: plate.y - height
        width: cat.width
        height: 84
        clip: true

        Cat {
            id: cat
            size: 72
            y: parent.height - (height / 2 + 0.78 * radius)
            awake: answer.text === "" ? 1 : 0

            Behavior on awake {
                NumberAnimation { duration: 160 }
            }
        }
    }
}
