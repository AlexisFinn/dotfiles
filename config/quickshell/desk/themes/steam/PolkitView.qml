import QtQuick
import qs.services.polkit
import qs.widgets

// The password dialog as a riveted plate under a lit keyhole: what asks for the privilege,
// what polkit answers to a wrong password, and the answer typed in a slot cut in a brass bar.
// The keyhole turns red when the password is refused.
Item {
    id: dialog

    readonly property var flow: Polkit.flow
    readonly property string complaint: flow?.supplementaryMessage || (flow?.failed ? "Mot de passe refusé." : "")

    // The plate stands `pad` inside the dialog, which leaves room for its shadow.
    readonly property int pad: 8

    implicitWidth: 500
    implicitHeight: lines.y + lines.implicitHeight + 24 + pad

    Plate {
        anchors.fill: parent
        anchors.margins: dialog.pad
    }

    Porthole {
        id: lock
        anchors.horizontalCenter: parent.horizontalCenter
        y: dialog.pad + 22
        tint: dialog.complaint !== "" ? Theme.alert : Theme.glow
        level: dialog.complaint !== "" ? 1 : 0.7

        // The keyhole, dark against the lit glass.
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height / 2 - 12
            width: 12
            height: 12
            radius: 6
            color: Theme.engraved
        }

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height / 2 - 4
            width: 5
            height: 15
            radius: 1
            color: Theme.engraved
        }
    }

    Column {
        id: lines
        x: dialog.pad + 36
        y: lock.y + lock.height + 12
        width: parent.width - 2 * x
        spacing: 12

        Heading {
            width: parent.width
            text: "Authentification"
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
            color: Theme.cream
        }

        Text {
            width: parent.width
            visible: text !== ""
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            textFormat: Text.PlainText
            text: dialog.complaint
            font.family: Theme.valueFont
            font.pixelSize: 14
            font.italic: true
            color: Theme.alert
        }

        Slot {
            width: parent.width

            Text {
                x: answer.x + 8
                width: answer.width - 8
                anchors.verticalCenter: parent.verticalCenter
                visible: answer.text === ""
                elide: Text.ElideRight
                textFormat: Text.PlainText
                text: dialog.flow?.inputPrompt || "Mot de passe"
                font: answer.font
                color: Theme.gilt
                opacity: 0.4
            }

            SecretInput {
                id: answer
                x: 11
                width: parent.width - 22
                anchors.verticalCenter: parent.verticalCenter
                font.family: Theme.fieldFont
                font.pixelSize: 18
                font.letterSpacing: 1.2
                color: Theme.glow
                selectionColor: Theme.bronze
                selectedTextColor: Theme.cream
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
            font.pixelSize: 13
            font.letterSpacing: 0.6
            color: Theme.gilt
            opacity: 0.65
        }
    }
}
