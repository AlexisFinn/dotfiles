import QtQuick
import Quickshell.Widgets
import qs.core
import qs.services.notifications

// The history of notifications as a tall lookout cabin: its title on the board under the
// eaves, and the closed notifications listed on the wall from the newest down.
Item {
    id: history

    implicitWidth: 440

    Cabin {
        id: cabin
        anchors.fill: parent
        title: "Notifications"
        seed: 7
        country: 34
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: (cabin.bodyTop + parent.height - cabin.country) / 2 - height / 2
        visible: Notifications.history.length === 0
        text: "Rien à signaler"
        font.family: Theme.labelFont
        font.pixelSize: 14
        color: Theme.textDim
    }

    ListView {
        id: list
        x: cabin.inset + 18
        y: cabin.bodyTop + 8
        width: parent.width - 2 * x
        height: clear.y - 10 - y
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
                color: Theme.glass
            }

            IconImage {
                id: picture
                y: 12
                implicitSize: 24
                visible: entry.modelData.icon !== ""
                source: entry.modelData.icon
            }

            Lamp {
                x: 1
                y: 13
                width: 20
                height: 20
                visible: !picture.visible
                tone: entry.modelData.critical ? Theme.ember : Theme.glow
            }

            Column {
                id: lines
                x: 36
                y: 9
                width: parent.width - x
                spacing: 2

                Text {
                    width: parent.width
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                    text: entry.modelData.summary
                    font.family: Theme.labelFont
                    font.pixelSize: 13
                    font.weight: Font.Bold
                    color: entry.modelData.critical ? Theme.ember : Theme.glowPale
                }

                Text {
                    width: parent.width
                    visible: text !== ""
                    wrapMode: Text.Wrap
                    maximumLineCount: 3
                    elide: Text.ElideRight
                    textFormat: Text.StyledText
                    text: entry.modelData.body
                    font.family: Theme.labelFont
                    font.pixelSize: 12
                    color: Theme.text
                }

                Text {
                    text: entry.modelData.app + "   ·   " + Clock.locale.toString(new Date(entry.modelData.time), "ddd HH:mm")
                    font.family: Theme.labelFont
                    font.pixelSize: 9
                    font.weight: Font.DemiBold
                    font.letterSpacing: 0.8
                    color: Theme.textDim
                }
            }
        }
    }

    Text {
        id: clear
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height - cabin.country - 12 - height
        visible: Notifications.history.length > 0
        text: "tout effacer"
        font.family: Theme.labelFont
        font.pixelSize: 10
        font.weight: Font.Bold
        font.capitalization: Font.AllUppercase
        font.letterSpacing: 2.5
        color: Theme.horizon

        MouseArea {
            anchors.fill: parent
            anchors.margins: -8
            onClicked: Notifications.clearHistory()
        }
    }
}
