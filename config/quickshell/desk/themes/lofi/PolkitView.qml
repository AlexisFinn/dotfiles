import QtQuick
import qs.services.polkit
import qs.widgets

// The password dialog as a card lit from above: its title between two bulbs, what asks for the
// privilege, what polkit answers to a wrong password, and the answer in a hollow edged with
// dusk, beside a bulb that lights up once something is typed.
Item {
    id: dialog

    readonly property var flow: Polkit.flow
    readonly property string complaint: flow?.supplementaryMessage || (flow?.failed ? "Mot de passe refusé." : "")

    // The pane stands `pad` inside the dialog, which leaves room for its shadow.
    readonly property int pad: 12

    implicitWidth: 500
    implicitHeight: lines.y + lines.implicitHeight + 20 + pad

    Sheet {
        anchors.fill: parent
        pad: dialog.pad
        radius: 14
        lampY: dialog.pad + 30
        reach: 210
        wash: 0.2
    }

    Column {
        id: lines
        x: dialog.pad + 34
        y: dialog.pad + 22
        width: parent.width - 2 * x
        spacing: 12

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            height: 24
            spacing: 4

            Bulb {
                anchors.verticalCenter: parent.verticalCenter
                stage: 2
                halo: true
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "Authentification"
                font.family: Theme.labelFont
                font.pixelSize: 15
                font.weight: Font.DemiBold
                font.letterSpacing: 2.5
                color: Theme.dusk
            }

            Bulb {
                anchors.verticalCenter: parent.verticalCenter
                stage: 2
                halo: true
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

        Rectangle {
            width: parent.width
            height: 44
            radius: 9
            color: Theme.faded(Theme.screen, 0.7)
            border.width: 1
            border.color: Theme.faded(dialog.complaint !== "" ? Theme.alert : Theme.dusk, answer.text === "" ? 0.3 : 0.6)

            Bulb {
                x: 8
                anchors.verticalCenter: parent.verticalCenter
                stage: answer.text === "" ? 1 : 2
                halo: true
                tint: dialog.complaint !== "" ? Theme.alert : Theme.glow
                tintDeep: dialog.complaint !== "" ? Theme.alertDeep : Theme.glowDeep
            }

            Text {
                x: answer.x + 4
                anchors.verticalCenter: answer.verticalCenter
                visible: answer.text === ""
                textFormat: Text.PlainText
                text: dialog.flow?.inputPrompt || "Mot de passe"
                font: answer.font
                color: Theme.textDim
                opacity: 0.55
            }

            SecretInput {
                id: answer
                x: 40
                width: parent.width - 58
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 1
                font.family: Theme.labelFont
                font.pixelSize: 16
                color: Theme.text
                selectionColor: Theme.duskShade
                selectedTextColor: Theme.text
                cursorDelegate: Rectangle {
                    width: 2
                    radius: 1
                    color: Theme.glow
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
