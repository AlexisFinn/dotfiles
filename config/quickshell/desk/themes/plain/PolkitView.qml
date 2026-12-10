import QtQuick
import qs.services.polkit
import qs.widgets

// The password dialog as a plain pane: what asks, what polkit answers to a wrong password, and
// the field.
Rectangle {
    id: pane

    readonly property var flow: Polkit.flow

    implicitWidth: 460
    implicitHeight: lines.implicitHeight + 44
    radius: 12
    color: Plain.pane
    border.width: 1
    border.color: Plain.edge

    Column {
        id: lines
        x: 22
        y: 22
        width: parent.width - 44
        spacing: 12

        Text {
            text: "Authentification requise"
            font.family: Plain.font
            font.pixelSize: 15
            font.weight: Font.DemiBold
            color: Plain.foreground
        }

        Text {
            width: parent.width
            wrapMode: Text.Wrap
            textFormat: Text.PlainText
            text: pane.flow?.message ?? ""
            font.family: Plain.font
            font.pixelSize: 13
            color: Plain.dim
        }

        Text {
            width: parent.width
            visible: text !== ""
            wrapMode: Text.Wrap
            textFormat: Text.PlainText
            text: pane.flow?.supplementaryMessage || (pane.flow?.failed ? "Mot de passe refusé." : "")
            font.family: Plain.font
            font.pixelSize: 13
            color: Plain.alert
        }

        Rectangle {
            width: parent.width
            height: 40
            radius: 8
            color: Qt.rgba(Plain.foreground.r, Plain.foreground.g, Plain.foreground.b, 0.06)
            border.width: 1
            border.color: answer.activeFocus ? Plain.accent : Plain.edge

            Text {
                x: 12
                anchors.verticalCenter: parent.verticalCenter
                visible: answer.text === ""
                textFormat: Text.PlainText
                text: pane.flow?.inputPrompt || "Mot de passe"
                font.family: Plain.font
                font.pixelSize: 13
                color: Plain.dim
                opacity: 0.7
            }

            SecretInput {
                id: answer
                x: 12
                width: parent.width - 24
                anchors.verticalCenter: parent.verticalCenter
                font.family: Plain.font
                font.pixelSize: 14
                color: Plain.foreground
                selectionColor: Plain.accent
            }
        }

        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: "Entrée  valider   ·   Échap  annuler"
            font.family: Plain.font
            font.pixelSize: 11
            color: Plain.dim
            opacity: 0.7
        }
    }
}
