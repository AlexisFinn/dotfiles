import QtQuick
import Quickshell.Widgets
import qs.core
import qs.services.notifications

// The history of notifications as a tall sign: its title on a plate at its head, and the closed
// notifications listed under it from the newest down, each beside the picture of its sender or
// an invented sign in tubes, red for a critical one.
Item {
    id: view

    implicitWidth: 440

    Casing {
        id: casing
        anchors.fill: parent
        anchors.margins: 8
        radius: 6

        Patina {
            anchors.fill: parent
            seed: 8
        }

        TubeFrame {
            anchors.fill: parent
            anchors.margins: 6
            radius: 7
        }

        TitlePlate {
            id: plate
            anchors.horizontalCenter: parent.horizontalCenter
            y: 20
            text: "Notifications"
        }

        Text {
            anchors.centerIn: parent
            visible: Notifications.history.length === 0
            text: "Rien à l'affiche"
            font.family: Theme.textFont
            font.pixelSize: 15
            color: Theme.textDim
        }

        ListView {
            id: list
            x: 26
            y: plate.y + plate.height + 12
            width: parent.width - 2 * x
            height: clear.y - 12 - y
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            model: Notifications.history

            delegate: Item {
                id: entry

                required property var modelData
                required property int index

                width: list.width
                height: lines.implicitHeight + 20

                Rectangle {
                    y: parent.height - 1
                    width: parent.width
                    height: 1
                    color: Theme.faded(Theme.metalLight, 0.45)
                }

                IconImage {
                    id: picture
                    y: 12
                    implicitSize: 24
                    visible: entry.modelData.icon !== ""
                    source: entry.modelData.icon
                }

                Glyph {
                    x: 3
                    y: 12
                    width: 18
                    height: 22
                    girth: 1.8
                    visible: !picture.visible
                    which: entry.index
                    color: entry.modelData.critical ? Theme.alert : Theme.ember
                }

                Column {
                    id: lines
                    x: 38
                    y: 9
                    width: parent.width - x
                    spacing: 1

                    Text {
                        width: parent.width
                        elide: Text.ElideRight
                        textFormat: Text.PlainText
                        text: entry.modelData.summary
                        font.family: Theme.textFont
                        font.pixelSize: 14
                        font.weight: Font.DemiBold
                        color: entry.modelData.critical ? Qt.lighter(Theme.alert, 1.35) : Theme.text
                    }

                    Text {
                        width: parent.width
                        visible: text !== ""
                        wrapMode: Text.Wrap
                        maximumLineCount: 3
                        elide: Text.ElideRight
                        textFormat: Text.StyledText
                        text: entry.modelData.body
                        font.family: Theme.textFont
                        font.pixelSize: 13
                        color: Theme.textDim
                    }

                    Text {
                        text: entry.modelData.app + "   ·   " + Clock.locale.toString(new Date(entry.modelData.time), "ddd HH:mm")
                        font.family: Theme.textFont
                        font.pixelSize: 10
                        font.letterSpacing: 0.6
                        color: Theme.textDim
                        opacity: 0.75
                    }
                }
            }
        }

        NeonText {
            id: clear
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height - 24 - height
            visible: Notifications.history.length > 0
            text: "tout effacer"
            color: Theme.rose
            font.pixelSize: 11
            font.capitalization: Font.AllUppercase
            font.letterSpacing: 2.5

            MouseArea {
                anchors.fill: parent
                anchors.margins: -8
                onClicked: Notifications.clearHistory()
            }
        }
    }
}
