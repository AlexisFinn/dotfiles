import QtQuick
import Quickshell.Widgets
import qs.core
import qs.services.notifications

// The history of notifications as a tall cartouche of the chart: its title over a gold rule,
// and the closed notifications listed from the newest down. With nothing to list, the cat
// sleeps in the middle of it.
Item {
    id: view

    // The closed notifications to list.
    property var entries: Notifications.history

    implicitWidth: 440

    Plate {
        id: plate
        anchors.fill: parent
        anchors.margins: 4
        tone: Theme.sheet
    }

    Legend {
        id: title
        anchors.horizontalCenter: parent.horizontalCenter
        y: 22
        text: "Notifications"
    }

    Column {
        anchors.centerIn: parent
        visible: view.entries.length === 0
        spacing: 6

        Cat {
            anchors.horizontalCenter: parent.horizontalCenter
            size: 84
            awake: 0
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Ciel dégagé"
            font.family: Theme.font
            font.pixelSize: 12
            font.weight: Font.Light
            font.capitalization: Font.AllUppercase
            font.letterSpacing: 3
            color: Theme.textDim
        }
    }

    ListView {
        id: list
        x: 26
        y: title.y + title.height + 14
        width: parent.width - 2 * x
        height: clear.y - 12 - y
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: view.entries

        delegate: Item {
            id: entry

            required property var modelData
            required property int index

            readonly property color tone: modelData.critical ? Theme.alert : Theme.goldPale

            width: list.width
            height: lines.implicitHeight + 22

            // A gold rule over each entry, dying out towards both ends.
            Rectangle {
                width: parent.width
                height: 1
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: Theme.faded(Theme.gold, 0) }
                    GradientStop { position: 0.5; color: Theme.faded(Theme.gold, 0.45) }
                    GradientStop { position: 1; color: Theme.faded(Theme.gold, 0) }
                }
            }

            IconImage {
                id: picture
                y: 13
                implicitSize: 24
                visible: entry.modelData.icon !== ""
                source: entry.modelData.icon
            }

            Emblem {
                x: -1
                y: 12
                width: 26
                height: 26
                visible: !picture.visible
                tone: entry.tone
            }

            Column {
                id: lines
                x: 36
                y: 10
                width: parent.width - x
                spacing: 2

                Text {
                    width: parent.width
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                    text: entry.modelData.summary
                    font.family: Theme.font
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                    color: entry.modelData.critical ? Theme.alert : Theme.text
                }

                Text {
                    width: parent.width
                    visible: text !== ""
                    wrapMode: Text.Wrap
                    maximumLineCount: 3
                    elide: Text.ElideRight
                    textFormat: Text.StyledText
                    text: entry.modelData.body
                    font.family: Theme.font
                    font.pixelSize: 12
                    color: Theme.faded(Theme.text, 0.75)
                }

                Text {
                    text: entry.modelData.app + "   ·   " + Clock.locale.toString(new Date(entry.modelData.time), "ddd HH:mm")
                    font.family: Theme.font
                    font.pixelSize: 9
                    font.capitalization: Font.AllUppercase
                    font.letterSpacing: 1.6
                    color: Theme.textDim
                }
            }
        }
    }

    Text {
        id: clear
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height - 24 - height
        visible: view.entries.length > 0
        text: "tout effacer"
        font.family: Theme.font
        font.pixelSize: 10
        font.capitalization: Font.AllUppercase
        font.letterSpacing: 2.8
        color: Theme.gold

        MouseArea {
            anchors.fill: parent
            anchors.margins: -8
            onClicked: Notifications.clearHistory()
        }
    }
}
