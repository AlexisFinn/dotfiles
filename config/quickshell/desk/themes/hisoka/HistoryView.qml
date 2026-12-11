import QtQuick
import Quickshell.Widgets
import qs.core
import qs.services.notifications

// The history of notifications as a tall slab of night on which the closed notifications are
// dealt, the newest on top: each a card with the initial of its sender for rank, a heart for a
// critical one.
Item {
    id: view

    readonly property int inset: 22

    implicitWidth: 440

    Rectangle {
        anchors.fill: parent
        radius: 14
        color: Theme.panel
        border.width: 1
        border.color: Theme.faded(Theme.gumDeep, 0.6)
    }

    Row {
        id: title
        anchors.horizontalCenter: parent.horizontalCenter
        y: 24
        spacing: 12

        Star {
            anchors.verticalCenter: parent.verticalCenter
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: "Notifications"
            font.family: Theme.labelFont
            font.pixelSize: 15
            font.weight: Font.Bold
            font.letterSpacing: 3
            font.capitalization: Font.AllUppercase
            color: Theme.text
        }

        Tear {
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    Text {
        anchors.centerIn: parent
        visible: Notifications.history.length === 0
        text: "Rien dans la manche"
        font.family: Theme.valueFont
        font.pixelSize: 16
        font.italic: true
        color: Theme.textDim
    }

    ListView {
        id: list
        x: view.inset
        y: title.y + title.height + 18
        width: parent.width - 2 * x
        height: clear.y - 14 - y
        clip: true
        spacing: 8
        boundsBehavior: Flickable.StopAtBounds
        model: Notifications.history

        delegate: Card {
            id: entry

            required property var modelData
            required property int index

            width: list.width
            height: lines.implicitHeight + 24
            rank: modelData.app !== "" ? modelData.app[0].toUpperCase() : "J"
            suit: modelData.critical ? 1 : 0
            indexSize: 13
            radius: 8
            lift: 0
            edge: modelData.critical ? Theme.red : Theme.cardShade

            IconImage {
                x: 34
                y: 13
                implicitSize: 24
                visible: entry.modelData.icon !== ""
                source: entry.modelData.icon
            }

            Column {
                id: lines
                x: entry.modelData.icon !== "" ? 68 : 38
                y: 11
                width: parent.width - x - 30
                spacing: 2

                Text {
                    width: parent.width
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                    text: entry.modelData.summary
                    font.family: Theme.labelFont
                    font.pixelSize: 14
                    font.weight: Font.Bold
                    color: entry.modelData.critical ? Theme.red : Theme.ink
                }

                Text {
                    width: parent.width
                    visible: text !== ""
                    wrapMode: Text.Wrap
                    maximumLineCount: 3
                    elide: Text.ElideRight
                    textFormat: Text.StyledText
                    text: entry.modelData.body
                    font.family: Theme.valueFont
                    font.pixelSize: 13
                    font.italic: true
                    color: Theme.inkDim
                }

                Text {
                    topPadding: 1
                    text: entry.modelData.app + "   ·   " + Clock.locale.toString(new Date(entry.modelData.time), "ddd HH:mm")
                    font.family: Theme.labelFont
                    font.pixelSize: 10
                    font.letterSpacing: 0.6
                    color: Theme.faded(Theme.inkDim, 0.85)
                }
            }
        }
    }

    // The action that empties the history: a label on a strand of gum.
    Gum {
        id: clear
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height - height - 20
        width: label.implicitWidth + 32
        height: 26
        visible: Notifications.history.length > 0
        tint: press.containsMouse ? Theme.gumLight : Theme.gum

        Text {
            id: label
            anchors.centerIn: parent
            text: "tout effacer"
            font.family: Theme.labelFont
            font.pixelSize: 11
            font.weight: Font.Bold
            font.letterSpacing: 1.2
            color: Theme.ink
        }

        MouseArea {
            id: press
            anchors.fill: parent
            anchors.margins: -6
            hoverEnabled: true
            onClicked: Notifications.clearHistory()
        }
    }
}
