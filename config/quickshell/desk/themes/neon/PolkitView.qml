import QtQuick
import qs.services.polkit
import qs.widgets

// The password dialog as a sign: its title on a plate, what asks for the privilege, what
// polkit answers to a wrong password, and the answer in a frame of cyan tube, which turns red
// after a refusal.
Item {
    id: dialog

    readonly property var flow: Polkit.flow
    readonly property string complaint: flow?.supplementaryMessage || (flow?.failed ? "Mot de passe refusé." : "")

    implicitWidth: 500
    implicitHeight: casing.height + 2 * casing.y

    Casing {
        id: casing
        x: 10
        y: 10
        width: parent.width - 2 * x
        height: lines.y + lines.implicitHeight + 24
        radius: 6

        Patina {
            anchors.fill: parent
            seed: 5
        }

        TubeFrame {
            anchors.fill: parent
            anchors.margins: 6
            radius: 7
        }

        Column {
            id: lines
            x: 34
            y: 24
            width: parent.width - 2 * x
            spacing: 12

            TitlePlate {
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
                color: Qt.lighter(Theme.alert, 1.35)
            }

            Rectangle {
                width: parent.width
                height: 44
                radius: 5
                color: Qt.rgba(0, 0, 0, 0.5)

                TubeFrame {
                    anchors.fill: parent
                    radius: 5
                    girth: 1.5
                    color: dialog.complaint !== "" ? Theme.alert : Theme.cyan
                }

                Text {
                    x: answer.x + 4
                    anchors.verticalCenter: parent.verticalCenter
                    visible: answer.text === ""
                    textFormat: Text.PlainText
                    text: dialog.flow?.inputPrompt || "Mot de passe"
                    font.family: Theme.textFont
                    font.pixelSize: 15
                    color: Theme.textDim
                    opacity: 0.6
                }

                SecretInput {
                    id: answer
                    x: 18
                    width: parent.width - 36
                    anchors.verticalCenter: parent.verticalCenter
                    font.family: Theme.textFont
                    font.pixelSize: 16
                    color: Theme.text
                    selectionColor: Theme.low(Theme.cyan)
                    selectedTextColor: Theme.text
                    cursorDelegate: Rectangle {
                        width: 2
                        radius: 1
                        color: Theme.cyan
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
                opacity: 0.7
            }
        }
    }
}
