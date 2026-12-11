import QtQuick
import qs.services.polkit
import qs.widgets

// The password dialog as a plate with faceted corners: its title, what asks for the
// privilege, what polkit answers to a wrong password, and the answer on a plate edged in
// turquoise, which turns red after a refusal.
Item {
    id: dialog

    readonly property var flow: Polkit.flow
    readonly property string complaint: flow?.supplementaryMessage || (flow?.failed ? "Mot de passe refusé." : "")
    readonly property bool refused: complaint !== ""

    implicitWidth: 500
    implicitHeight: plate.height + 2 * plate.y

    Plate {
        id: plate
        x: 10
        y: 10
        width: parent.width - 2 * x
        height: lines.y + lines.implicitHeight + 24
        cut: 16
        seed: 6

        Column {
            id: lines
            x: 34
            y: 24
            width: parent.width - 2 * x
            spacing: 12

            Heading {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "Authentification"
                family: dialog.refused ? "red" : "teal"
            }

            Text {
                width: parent.width
                topPadding: 2
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                textFormat: Text.PlainText
                text: dialog.flow?.message ?? ""
                font.family: Theme.textFont
                font.pixelSize: 15
                color: Theme.text
            }

            Text {
                width: parent.width
                visible: text !== ""
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                textFormat: Text.PlainText
                text: dialog.complaint
                font.family: Theme.textFont
                font.pixelSize: 13
                font.weight: Font.DemiBold
                color: Theme.salmon
            }

            Plate {
                width: parent.width
                height: 44
                cut: 8
                seed: 5
                family: dialog.refused ? "red" : "teal"
                spark: family
                edge: dialog.refused ? Theme.alert : Theme.teal

                Text {
                    x: answer.x + 4
                    anchors.verticalCenter: parent.verticalCenter
                    visible: answer.text === ""
                    textFormat: Text.PlainText
                    text: dialog.flow?.inputPrompt || "Mot de passe"
                    font.family: Theme.textFont
                    font.pixelSize: 15
                    color: Theme.textDim
                    opacity: 0.7
                }

                SecretInput {
                    id: answer
                    x: 24
                    width: parent.width - 48
                    anchors.verticalCenter: parent.verticalCenter
                    font.family: Theme.textFont
                    font.pixelSize: 16
                    color: Theme.bone
                    selectionColor: Theme.tealMid
                    selectedTextColor: Theme.bone
                    cursorDelegate: Rectangle {
                        width: 2
                        color: Theme.eye
                    }
                }
            }

            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: "Entrée  valider   ·   Échap  annuler"
                font.family: Theme.textFont
                font.pixelSize: 11
                font.letterSpacing: 0.5
                color: Theme.textDim
                opacity: 0.8
            }
        }
    }
}
