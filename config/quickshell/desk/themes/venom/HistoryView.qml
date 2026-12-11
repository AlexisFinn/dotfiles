import QtQuick
import Quickshell.Widgets
import qs.core
import qs.services.notifications

// The history of notifications as a tall plate with faceted corners: its title at its head,
// and the closed notifications listed under it from the newest down, each beside the picture
// of its sender or a cut stone, red for a critical one.
Item {
    id: view

    implicitWidth: 440

    Plate {
        id: plate
        anchors.fill: parent
        anchors.margins: 8
        cut: 16
        seed: 3

        Heading {
            id: heading
            anchors.horizontalCenter: parent.horizontalCenter
            y: 20
            text: "Notifications"
        }

        Text {
            anchors.centerIn: parent
            visible: Notifications.history.length === 0
            text: "Rien à se mettre sous la dent"
            font.family: Theme.textFont
            font.pixelSize: 15
            color: Theme.textDim
        }

        ListView {
            id: list
            x: 26
            y: heading.y + heading.height + 12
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
                    color: Theme.tealDeep
                }

                IconImage {
                    id: picture
                    y: 12
                    implicitSize: 24
                    visible: entry.modelData.icon !== ""
                    source: entry.modelData.icon
                }

                Shard {
                    x: 5
                    y: 12
                    width: 14
                    height: 19
                    visible: !picture.visible
                    family: entry.modelData.critical ? "red" : "teal"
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
                        color: entry.modelData.critical ? Theme.salmon : Theme.bone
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
                        opacity: 0.8
                    }
                }
            }
        }

        Text {
            id: clear
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height - 22 - height
            visible: Notifications.history.length > 0
            text: "tout effacer"
            font.family: Theme.titleFont
            font.pixelSize: 11
            font.weight: Font.Bold
            font.capitalization: Font.AllUppercase
            font.letterSpacing: 2.5
            color: Theme.coral

            MouseArea {
                anchors.fill: parent
                anchors.margins: -8
                onClicked: Notifications.clearHistory()
            }
        }
    }
}
