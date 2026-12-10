import QtQuick
import Quickshell.Widgets
import qs.core
import qs.services.notifications

// The history of notifications as a tall pane wreathed by the vine, in bloom at one corner:
// the closed notifications from the newest down, a fine line between them, and a hollow to
// press to forget them all.
Item {
    id: history

    implicitWidth: 440

    Bower {
        anchors.fill: parent
        bloom: 10

        Row {
            id: header
            anchors.horizontalCenter: parent.horizontalCenter
            y: 24
            height: 24
            spacing: 10

            Sprout {
                anchors.verticalCenter: parent.verticalCenter
                stage: 1
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "Notifications"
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

        Column {
            anchors.centerIn: parent
            visible: Notifications.history.length === 0
            spacing: 10

            Sprout {
                anchors.horizontalCenter: parent.horizontalCenter
                stage: 1
                opacity: 0.7
            }

            Text {
                text: "Pas une feuille ne bouge"
                font.family: Theme.valueFont
                font.pixelSize: 15
                font.italic: true
                color: Theme.textDim
            }
        }

        ListView {
            id: list
            x: 26
            y: header.y + header.height + 14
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
                    color: Theme.faded(Theme.leaf, 0.16)
                }

                IconImage {
                    id: picture
                    y: 13
                    implicitSize: 24
                    visible: entry.modelData.icon !== ""
                    source: entry.modelData.icon
                }

                // Without a picture, leaves; a red flower for a critical one.
                Sprout {
                    x: 4
                    y: 15
                    visible: !picture.visible
                    stage: entry.modelData.critical ? 2 : 1
                    tint: Theme.alert
                    tintDeep: Theme.alertDeep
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
                        font.family: Theme.valueFont
                        font.pixelSize: 13
                        color: Theme.faded(Theme.text, 0.75)
                    }

                    Text {
                        text: entry.modelData.app + "   ·   " + Clock.locale.toString(new Date(entry.modelData.time), "ddd HH:mm")
                        font.family: Theme.valueFont
                        font.pixelSize: 12
                        font.italic: true
                        color: Theme.textDim
                        opacity: 0.75
                    }
                }
            }
        }

        Rectangle {
            id: clear
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height - height - 20
            width: label.implicitWidth + 36
            height: 30
            radius: height / 2
            visible: Notifications.history.length > 0
            color: Qt.rgba(0, 0, 0, 0.28)
            border.width: 1
            border.color: Theme.faded(Theme.leaf, press.containsMouse ? 0.65 : 0.35)

            Text {
                id: label
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 1
                text: "tout effacer"
                font.family: Theme.labelFont
                font.pixelSize: 12
                font.letterSpacing: 1.2
                color: press.containsMouse ? Theme.text : Theme.textDim
            }

            MouseArea {
                id: press
                anchors.fill: parent
                hoverEnabled: true
                onClicked: Notifications.clearHistory()
            }
        }
    }
}
