import QtQuick
import Quickshell.Widgets
import qs.core
import qs.services.notifications

// The history of notifications as a tall housing of the suit: its title on a name tag over a
// stroke in the colours of the jellyfish, and the closed notifications listed from the newest
// down, each beside its picture or a jellyfish.
Item {
    id: history

    implicitWidth: 440

    Casing {
        anchors.fill: parent
        cut: 12
        hatches: 6
    }

    NamePlate {
        id: plate
        anchors.horizontalCenter: parent.horizontalCenter
        y: 16
        text: "Notifications"
    }

    SpectrumBar {
        id: rule
        x: 20
        y: plate.y + plate.height + 12
        width: parent.width - 2 * x
        height: 2
    }

    Text {
        anchors.centerIn: parent
        visible: Notifications.history.length === 0
        text: "Silence radio"
        font.family: Theme.labelFont
        font.pixelSize: 15
        color: Theme.textDim
    }

    ListView {
        id: list
        x: 20
        y: rule.y + 10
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
                color: Theme.faded(Theme.cream, 0.14)
            }

            IconImage {
                id: picture
                y: 12
                implicitSize: 24
                visible: entry.modelData.icon !== ""
                source: entry.modelData.icon
            }

            Medusa {
                x: 2
                y: 11
                visible: !picture.visible
                tones: entry.modelData.critical ? Theme.alertTones : Theme.spectrum
            }

            Column {
                id: lines
                x: 36
                y: 9
                width: parent.width - x
                spacing: 1

                Text {
                    width: parent.width
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                    text: entry.modelData.summary
                    font.family: Theme.labelFont
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                    color: entry.modelData.critical ? Theme.alert : Theme.cream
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
                    font.pixelSize: 13
                    color: Theme.faded(Theme.cream, 0.72)
                }

                Text {
                    text: entry.modelData.app + "   ·   " + Clock.locale.toString(new Date(entry.modelData.time), "ddd HH:mm")
                    font.family: Theme.valueFont
                    font.pixelSize: 10
                    color: Theme.textDim
                }
            }
        }
    }

    Text {
        id: clear
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height - 20 - height
        visible: Notifications.history.length > 0
        text: "tout effacer"
        font.family: Theme.labelFont
        font.pixelSize: 11
        font.weight: Font.DemiBold
        font.capitalization: Font.AllUppercase
        font.letterSpacing: 2.5
        color: Theme.pink

        MouseArea {
            anchors.fill: parent
            anchors.margins: -8
            onClicked: Notifications.clearHistory()
        }
    }
}
