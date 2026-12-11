import QtQuick
import Quickshell.Services.Notifications
import Quickshell.Widgets
import qs.services.notifications

// A notification as a small sign: the picture of its sender or an invented sign in tubes, the
// name of the sender in amber tubes, its title and its text, in a frame of orange tube. A
// critical one has its frame, its sign and the name of its sender in red.
Item {
    id: card

    // The notification to show; null until the surface hands it over.
    property var notification: null

    readonly property bool critical: notification?.urgency === NotificationUrgency.Critical
    readonly property string picture: notification ? Notifications.picture(notification) : ""
    readonly property color tint: critical ? Theme.alert : Theme.ember

    implicitWidth: 420
    implicitHeight: casing.height + 2 * casing.y

    Casing {
        id: casing
        x: 8
        y: 8
        width: parent.width - 2 * x
        height: Math.max(texts.implicitHeight, 40) + 28

        TubeFrame {
            anchors.fill: parent
            anchors.margins: 4
            radius: 4
            girth: 1.5
            color: card.tint
        }

        Glyph {
            x: 22
            y: 18
            width: 26
            height: 32
            girth: 2.2
            visible: card.picture === ""
            which: (card.notification?.id ?? 0) % 6
            color: card.tint
        }

        IconImage {
            x: 17
            y: 16
            implicitSize: 36
            visible: card.picture !== ""
            source: card.picture
        }

        Column {
            id: texts
            x: 68
            y: 13
            width: parent.width - x - 20
            spacing: 2

            NeonText {
                width: Math.min(implicitWidth, parent.width)
                visible: text !== ""
                text: card.notification?.appName ?? ""
                color: card.critical ? Theme.alert : Theme.amber
                font.pixelSize: 10
                font.capitalization: Font.AllUppercase
                font.letterSpacing: 2.2
            }

            Text {
                width: parent.width
                elide: Text.ElideRight
                textFormat: Text.PlainText
                text: card.notification?.summary ?? ""
                font.family: Theme.textFont
                font.pixelSize: 15
                font.weight: Font.DemiBold
                color: Theme.text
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
