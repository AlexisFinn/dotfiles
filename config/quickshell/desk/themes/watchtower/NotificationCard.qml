import QtQuick
import Quickshell.Services.Notifications
import Quickshell.Widgets
import qs.services.notifications

// A notification as a ranger board over a strip of ranges and pines: the picture of its sender
// or a lit window, the name of the sender written small, its title and its text. A critical
// one is edged in ember, and its window burns red.
Item {
    id: card

    // The notification to show; null until the surface hands it over.
    property var notification: null

    readonly property bool critical: notification?.urgency === NotificationUrgency.Critical
    readonly property string picture: notification ? Notifications.picture(notification) : ""

    implicitWidth: 420
    implicitHeight: board.height + 8

    Board {
        id: board
        x: 6
        y: 4
        width: parent.width - 2 * x
        height: Math.max(texts.implicitHeight, 38) + 24 + country
        seed: ((card.notification?.id ?? 1) % 13) + 2
        country: 26
        border.width: card.critical ? 2 : 1
        border.color: card.critical ? Theme.ember : Theme.rim

        Lamp {
            x: 18
            y: 16
            visible: card.picture === ""
            tone: card.critical ? Theme.ember : Theme.glow
        }

        IconImage {
            x: 15
            y: 13
            implicitSize: 36
            visible: card.picture !== ""
            source: card.picture
        }

        Column {
            id: texts
            x: 64
            y: 11
            width: parent.width - x - 18
            spacing: 2

            Text {
                width: parent.width
                elide: Text.ElideRight
                textFormat: Text.PlainText
                text: card.notification?.appName ?? ""
                visible: text !== ""
                font.family: Theme.labelFont
                font.pixelSize: 9
                font.weight: Font.Bold
                font.capitalization: Font.AllUppercase
                font.letterSpacing: 2.2
                color: card.critical ? Theme.ember : Theme.horizon
            }

            Text {
                width: parent.width
                elide: Text.ElideRight
                textFormat: Text.PlainText
                text: card.notification?.summary ?? ""
                font.family: Theme.labelFont
                font.pixelSize: 14
                font.weight: Font.Bold
                color: card.critical ? Theme.glowPale : Theme.glow
            }

            Text {
                width: parent.width
                visible: text !== ""
                wrapMode: Text.Wrap
                maximumLineCount: 4
                elide: Text.ElideRight
                textFormat: Text.StyledText
                text: card.notification?.body ?? ""
                font.family: Theme.labelFont
                font.pixelSize: 13
                color: Theme.text
            }
        }
    }
}
