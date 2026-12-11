import QtQuick
import Quickshell.Services.Notifications
import Quickshell.Widgets
import qs.services.notifications

// A notification as a black plate with faceted corners: the picture of its sender or a cut
// stone, the name of the sender in turquoise, its title and its text. A critical one has its
// edge, its facets, its stone and the name of its sender in red.
Item {
    id: card

    // The notification to show; null until the surface hands it over.
    property var notification: null

    readonly property bool critical: notification?.urgency === NotificationUrgency.Critical
    readonly property string picture: notification ? Notifications.picture(notification) : ""
    readonly property string family: critical ? "red" : "teal"

    implicitWidth: 420
    implicitHeight: plate.height + 2 * plate.y

    Plate {
        id: plate
        x: 8
        y: 8
        width: parent.width - 2 * x
        height: Math.max(texts.implicitHeight, 40) + 28
        cut: 12
        seed: 2
        family: card.critical ? "red" : "dead"
        spark: card.family
        edge: card.critical ? Theme.red : Theme.tealDeep

        Shard {
            x: 26
            y: 17
            width: 24
            height: 32
            visible: card.picture === ""
            family: card.family
        }

        IconImage {
            x: 20
            y: 15
            implicitSize: 36
            visible: card.picture !== ""
            source: card.picture
        }

        Column {
            id: texts
            x: 70
            y: 13
            width: parent.width - x - 22
            spacing: 2

            Text {
                width: Math.min(implicitWidth, parent.width)
                visible: text !== ""
                elide: Text.ElideRight
                textFormat: Text.PlainText
                text: card.notification?.appName ?? ""
                font.family: Theme.titleFont
                font.pixelSize: 10
                font.weight: Font.Bold
                font.capitalization: Font.AllUppercase
                font.letterSpacing: 2.2
                color: card.critical ? Theme.coral : Theme.eye
            }

            Text {
                width: parent.width
                elide: Text.ElideRight
                textFormat: Text.PlainText
                text: card.notification?.summary ?? ""
                font.family: Theme.textFont
                font.pixelSize: 15
                font.weight: Font.DemiBold
                color: Theme.bone
            }

            Text {
                width: parent.width
                visible: text !== ""
                wrapMode: Text.Wrap
                maximumLineCount: 4
                elide: Text.ElideRight
                textFormat: Text.StyledText
                text: card.notification?.body ?? ""
                font.family: Theme.textFont
                font.pixelSize: 13
                color: Theme.textDim
            }
        }
    }
}
