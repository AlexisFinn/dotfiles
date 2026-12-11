import QtQuick
import qs.services.launcher
import qs.widgets

// The sheet of the chart in the launcher: what is asked as a name of the chart, the search
// field, what a menu has to say, the matches with the selected one beside a shining star over
// a gold rule, and the keys. Only its first `revealed` pixels show, from the top down, and
// what is written on it stays where it is.
Item {
    id: sheet

    property real revealed: height
    property int rowHeight: 44

    // How tall the message of the menu is, with the gap above it; 0 without a message.
    readonly property real messageRoom: message.visible ? message.height + 8 : 0

    Item {
        width: parent.width
        height: Math.min(sheet.revealed, parent.height)
        clip: true

        Rectangle {
            width: sheet.width
            height: sheet.height
            color: Theme.sheet
        }

        Item {
            id: page
            x: 30
            y: 16
            width: sheet.width - 2 * x
            height: sheet.height - y - 14

            Legend {
                id: title
                anchors.horizontalCenter: parent.horizontalCenter
                text: Launcher.menu ? Launcher.menu.prompt : "Applications"
                room: 400
            }

            // The search field: a hollow ruled in gold, behind the ringed point that marks a
            // place on the chart.
            Rectangle {
                id: field
                y: 44
                width: parent.width
                height: 44
                radius: 2
                color: Theme.faded(Theme.nightDeep, 0.55)
                border.width: 1
                border.color: Theme.faded(Theme.gold, input.text === "" ? 0.4 : 0.8)

                Rectangle {
                    x: 15
                    anchors.verticalCenter: parent.verticalCenter
                    width: 14
                    height: 14
                    radius: 7
                    color: "transparent"
                    border.width: 1
                    border.color: Theme.faded(Theme.gold, 0.8)
                    antialiasing: true

                    Rectangle {
                        anchors.centerIn: parent
                        width: 4
                        height: 4
                        radius: 2
                        color: Theme.goldPale
                    }
                }

                Text {
                    id: count
                    anchors.right: parent.right
                    anchors.rightMargin: 16
                    anchors.verticalCenter: parent.verticalCenter
                    visible: Launcher.hasList
                    text: Launcher.results.length + " / " + Launcher.rows.length
                    font.family: Theme.font
                    font.pixelSize: 11
                    font.letterSpacing: 1.5
                    color: Theme.textDim
                }

                SearchInput {
                    id: input
                    x: 42
                    width: parent.width - x - 18 - (count.visible ? count.width + 12 : 0)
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

                Text {
                    x: input.x + 3
                    width: input.width - 3
                    anchors.verticalCenter: input.verticalCenter
                    visible: input.text === ""
                    elide: Text.ElideRight
                    text: Launcher.menu ? Launcher.menu.placeholder : "Quelle étoile cherches-tu ?"
                    font.family: Theme.font
                    font.pixelSize: 15
                    font.weight: Font.Light
                    color: Theme.faded(Theme.textDim, 0.75)
                }
            }

            Text {
                id: message
                y: field.y + field.height + 10
                width: parent.width
                visible: text !== ""
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                text: Launcher.menu?.message ?? ""
                font.family: Theme.font
                font.pixelSize: 13
                color: Theme.textDim
            }

            ListView {
                id: list
                y: (message.visible ? message.y + message.height : field.y + field.height) + 10
                width: parent.width
                // As tall as a whole number of rows.
                height: Math.floor((hint.y - 8 - y) / sheet.rowHeight) * sheet.rowHeight
                visible: Launcher.hasList
                clip: true
                model: Launcher.results
                currentIndex: Launcher.selected
                highlightMoveDuration: 0
                boundsBehavior: Flickable.StopAtBounds

                delegate: ChartRow {
                    width: list.width
                    height: sheet.rowHeight
                }
            }

            Text {
                id: hint
                y: parent.height - height
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: (Launcher.hasList ? "Entrée  choisir   ·   Tab  suivant" : "Entrée  valider") + "   ·   Échap  fermer"
                font.family: Theme.font
                font.pixelSize: 10
                font.capitalization: Font.AllUppercase
                font.letterSpacing: 1.6
                color: Theme.faded(Theme.textDim, 0.75)
            }
        }
    }
}
