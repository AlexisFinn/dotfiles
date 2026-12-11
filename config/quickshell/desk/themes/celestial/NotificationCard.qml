import QtQuick
import Quickshell.Services.Notifications
import Quickshell.Widgets
import qs.services.notifications

// A notification as a cartouche of the chart: the picture of its sender or a shining star, the
// name of the sender in small capitals, its title and its text. A critical one is ruled and
// lettered in red.
Item {
    id: card

    // The notification to show; null until the surface hands it over.
    property var notification: null

    readonly property bool critical: notification?.urgency === NotificationUrgency.Critical
    readonly property string picture: notification ? Notifications.picture(notification) : ""

    implicitWidth: 420
    implicitHeight: plate.height + 2 * plate.y

    Plate {
        id: plate
        x: 4
        y: 4
        width: parent.width - 2 * x
        height: Math.max(texts.implicitHeight, 38) + 26
        tone: Theme.sheet
        rule: card.critical ? Theme.alert : Theme.gold

        Emblem {
            x: 15
            y: 14
            visible: card.picture === ""
            tone: card.critical ? Theme.alert : Theme.goldPale
        }

        IconImage {
            x: 15
            y: 14
            implicitSize: 36
            visible: card.picture !== ""
            source: card.picture
        }

        Column {
            id: texts
            x: 66
            y: 12
            width: parent.width - x - 20
            spacing: 3

            Text {
                width: parent.width
                elide: Text.ElideRight
                textFormat: Text.PlainText
                text: card.notification?.appName ?? ""
                visible: text !== ""
                font.family: Theme.font
                font.pixelSize: 10
                font.capitalization: Font.AllUppercase
                font.letterSpacing: 2.6
                color: card.critical ? Theme.alert : Theme.gold
            }

            Text {
                width: parent.width
                elide: Text.ElideRight
                textFormat: Text.PlainText
                text: card.notification?.summary ?? ""
                font.family: Theme.font
                font.pixelSize: 15
                font.weight: Font.DemiBold
                color: card.critical ? Theme.alert : Theme.text
            }

            Text {
                width: parent.width
                visible: text !== ""
                wrapMode: Text.Wrap
                maximumLineCount: 4
                elide: Text.ElideRight
                textFormat: Text.StyledText
                text: card.notification?.body ?? ""
                font.family: Theme.font
                font.pixelSize: 13
                color: Theme.faded(Theme.text, 0.8)
            }
        }
    }
}
