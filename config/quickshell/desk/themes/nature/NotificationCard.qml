import QtQuick
import Quickshell.Services.Notifications
import Quickshell.Widgets
import qs.services.notifications

// A notification as a small pane with a sprig of vine climbing round its top left corner: the
// picture of its sender or a blossom in a hollow, the name of the sender, its title and its
// text. On a critical one a red flower opens at the corner and the pane is edged in red.
Item {
    id: card

    // The notification to show; null until the surface hands it over.
    property var notification: null

    readonly property bool critical: notification?.urgency === NotificationUrgency.Critical
    readonly property string picture: notification ? Notifications.picture(notification) : ""
    readonly property color tint: critical ? Theme.alert : Theme.petal

    implicitWidth: 420
    implicitHeight: Math.max(texts.implicitHeight, 38) + 30 + 2 * frame.margin

    Bower {
        id: frame
        anchors.fill: parent
        margin: 14
        radius: 16
        wave: 40
        leafLength: 12
        // The sprig climbs the whole left side, by whole crossings of its stems.
        vineBack: 20 * Math.floor((height - 2 * margin - 8) / 20)
        vineAhead: 160
        alert: card.critical
        bloom: card.critical ? 8 : 0

        // Without a picture, a blossom in a shaded hollow.
        Rectangle {
            x: 18
            y: 15
            width: 38
            height: 38
            radius: 19
            visible: card.picture === ""
            color: Qt.rgba(0, 0, 0, 0.28)
            border.width: 1
            border.color: Theme.faded(card.critical ? Theme.alert : Theme.leaf, 0.4)

            Sprout {
                anchors.centerIn: parent
                stage: 2
                tint: card.tint
                tintDeep: card.critical ? Theme.alertDeep : Theme.petalDeep
            }
        }

        IconImage {
            x: 19
            y: 16
            implicitSize: 36
            visible: card.picture !== ""
            source: card.picture
        }

        Column {
            id: texts
            x: 70
            y: 14
            width: parent.width - x - 20
            spacing: 2

            Text {
                width: parent.width
                elide: Text.ElideRight
                textFormat: Text.PlainText
                text: card.notification?.appName ?? ""
                visible: text !== ""
                font.family: Theme.labelFont
                font.pixelSize: 11
                font.weight: Font.Medium
                font.letterSpacing: 1.2
                color: card.tint
                opacity: 0.9
            }

            Text {
                width: parent.width
                elide: Text.ElideRight
                textFormat: Text.PlainText
                text: card.notification?.summary ?? ""
                font.family: Theme.labelFont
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
                font.family: Theme.valueFont
                font.pixelSize: 14
                color: Theme.faded(Theme.text, 0.86)
            }
        }
    }
}
