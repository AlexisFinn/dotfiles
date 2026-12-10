import QtQuick
import qs.services.polkit
import qs.widgets

// The password dialog as a pane wreathed by the vine, in bloom at one corner: what asks for
// the privilege, what polkit answers to a wrong password, and the answer in a shaded hollow
// whose bud opens once something is typed.
Item {
    id: dialog

    readonly property var flow: Polkit.flow
    readonly property string complaint: flow?.supplementaryMessage || (flow?.failed ? "Mot de passe refusé." : "")

    implicitWidth: 500
    implicitHeight: lines.implicitHeight + 46 + 2 * frame.margin

    Bower {
        id: frame
        anchors.fill: parent
        bloom: 10

        Column {
            id: lines
            x: 34
            y: 24
            width: parent.width - 2 * x
            spacing: 12

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                height: 24
                spacing: 10

                Sprout {
                    anchors.verticalCenter: parent.verticalCenter
                    stage: 1
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Authentification"
                    font.family: Theme.labelFont
                    font.pixelSize: 15
                    font.weight: Font.DemiBold
                    font.letterSpacing: 2.5
                    color: Theme.petal
                }

                Sprout {
                    anchors.verticalCenter: parent.verticalCenter
                    stage: 1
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
                radius: height / 2
                color: Qt.rgba(0, 0, 0, 0.28)
                border.width: 1
                border.color: Theme.faded(dialog.complaint !== "" ? Theme.alert : Theme.leaf, answer.text === "" ? 0.35 : 0.65)

                Sprout {
                    x: 16
                    anchors.verticalCenter: parent.verticalCenter
                    stage: answer.text === "" ? 0 : 2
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
                    x: 42
                    width: parent.width - 64
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: 1
                    font.family: Theme.labelFont
                    font.pixelSize: 16
                    color: Theme.text
                    selectionColor: Theme.leafDeep
                    selectedTextColor: Theme.text
                    cursorDelegate: Rectangle {
                        width: 2
                        radius: 1
                        color: Theme.petal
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
