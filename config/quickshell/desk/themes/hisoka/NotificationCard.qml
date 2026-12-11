import QtQuick
import Quickshell.Services.Notifications
import Quickshell.Widgets
import qs.services.notifications

// A notification as a playing card stuck to the screen with a dab of gum: its rank is the
// initial of its sender, beside the picture of the sender or the pip of the card, then the name
// of the sender, its title and its text. A critical one is a heart, edged in red.
Item {
    id: card

    // The notification to show; null until the surface hands it over.
    property var notification: null

    readonly property bool critical: notification?.urgency === NotificationUrgency.Critical
    readonly property string picture: notification ? Notifications.picture(notification) : ""
    readonly property string sender: notification?.appName ?? ""

    // The card stands `pad` inside the item, which leaves room for its shadow and the gum.
    readonly property int pad: 8

    implicitWidth: 420
    implicitHeight: Math.max(texts.implicitHeight, 44) + 30 + 2 * pad

    Card {
        anchors.fill: parent
        anchors.margins: card.pad
        rank: card.sender !== "" ? card.sender[0].toUpperCase() : "J"
        suit: card.critical ? 1 : 0
        indexSize: 15
        radius: 10
        edge: card.critical ? Theme.red : Theme.cardShade
    }

    Gum {
        x: parent.width - width - 2
        y: 5
        width: 30
        height: 13
        rotation: 32
    }

    Text {
        x: card.pad + 36
        y: card.pad + 8
        width: 40
        height: 44
        visible: card.picture === ""
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: Theme.suit(card.critical ? 1 : 0)
        font.family: Theme.suitFont
        font.pixelSize: 38
        color: Theme.suitColor(card.critical ? 1 : 0)
    }

    IconImage {
        x: card.pad + 38
        y: card.pad + 14
        implicitSize: 36
        visible: card.picture !== ""
        source: card.picture
    }

    Column {
        id: texts
        x: card.pad + 88
        y: card.pad + 14
        width: parent.width - x - card.pad - 34
        spacing: 3

        Text {
            width: parent.width
            elide: Text.ElideRight
            textFormat: Text.PlainText
            text: card.sender
            visible: text !== ""
            font.family: Theme.labelFont
            font.pixelSize: 10
            font.weight: Font.Bold
            font.letterSpacing: 2
            font.capitalization: Font.AllUppercase
            color: card.critical ? Theme.red : Theme.gumDeep
        }

        Text {
            width: parent.width
            elide: Text.ElideRight
            textFormat: Text.PlainText
            text: card.notification?.summary ?? ""
            font.family: Theme.labelFont
            font.pixelSize: 15
            font.weight: Font.Bold
            color: card.critical ? Theme.red : Theme.ink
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
            font.italic: true
            color: Theme.inkDim
        }
    }
}
