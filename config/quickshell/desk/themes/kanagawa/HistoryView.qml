import QtQuick
import Quickshell.Widgets
import qs.core
import qs.services.notifications

// The history of notifications as a tall print standing in the sea: the closed notifications
// listed from the newest down, each with the picture of its sender or a seal, red for a
// critical one.
Item {
    id: view

    // The sheet stands `pad` inside the panel, which leaves room for its shadow.
    readonly property int pad: 10
    readonly property int inset: pad + 28

    implicitWidth: 440

    Paper {
        anchors.fill: parent
        pad: view.pad
        margin: 7
        sky: 0.25
    }

    Item {
        id: sea
        x: view.pad + 8
        y: parent.height - view.pad - 8 - height
        width: parent.width - 2 * x
        height: 44
        clip: true

        Swell {
            width: parent.width
            height: parent.height + 4
            period: 150
            rise: 24
            lead: 40
            crown: 6
        }
    }

    Row {
        id: title
        anchors.horizontalCenter: parent.horizontalCenter
        y: view.pad + 26
        spacing: 10

        Seal {
            anchors.verticalCenter: parent.verticalCenter
            size: 24
            character: "報"
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: "Notifications"
            font.family: Theme.labelFont
            font.pixelSize: 17
            font.weight: Font.Bold
            font.letterSpacing: 3
            font.capitalization: Font.AllUppercase
            color: Theme.ink
        }
    }

    Text {
        anchors.centerIn: parent
        visible: Notifications.history.length === 0
        text: "La mer est calme"
        font.family: Theme.valueFont
        font.pixelSize: 16
        font.italic: true
        color: Theme.textDim
    }

    ListView {
        id: list
        x: view.inset
        y: title.y + title.height + 16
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
            height: lines.implicitHeight + 22

            Rectangle {
                y: parent.height - 1
                width: parent.width
                height: 1
                color: Theme.faded(Theme.indigo, 0.3)
            }

            IconImage {
                id: picture
                x: 1
                y: 12
                implicitSize: 24
                visible: entry.modelData.icon !== ""
                source: entry.modelData.icon
            }

            Seal {
                x: 2
                y: 13
                size: 22
                visible: !picture.visible
                character: entry.modelData.critical ? "急" : "報"
                tint: entry.modelData.critical ? Theme.seal : Theme.indigo
            }

            Column {
                id: lines
                x: 38
                y: 10
                width: parent.width - x
                spacing: 2

                Text {
                    width: parent.width
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                    text: entry.modelData.summary
                    font.family: Theme.labelFont
                    font.pixelSize: 15
                    font.weight: Font.Bold
                    color: entry.modelData.critical ? Theme.sealDeep : Theme.ink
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
                    color: Theme.textDim
                }

                Text {
                    topPadding: 1
                    text: entry.modelData.app + "   ·   " + Clock.locale.toString(new Date(entry.modelData.time), "ddd HH:mm")
                    font.family: Theme.labelFont
                    font.pixelSize: 11
                    font.letterSpacing: 0.6
                    color: Theme.faded(Theme.textDim, 0.8)
                }
            }
        }
    }

    // The action that empties the history: a label between two ink lines.
    Rectangle {
        id: clear
        anchors.horizontalCenter: parent.horizontalCenter
        y: sea.y - height - 10
        width: label.implicitWidth + 28
        height: 26
        visible: Notifications.history.length > 0
        color: Theme.faded(Theme.pale, press.containsMouse ? 0.6 : 0)
        border.width: 1
        border.color: Theme.indigo

        Text {
            id: label
            anchors.centerIn: parent
            text: "tout effacer"
            font.family: Theme.labelFont
            font.pixelSize: 12
            font.italic: true
            font.letterSpacing: 1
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
