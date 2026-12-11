import QtQuick
import Quickshell.Services.Notifications
import Quickshell.Widgets
import qs.services.notifications

// A notification as a small print: the picture of its sender, or a seal when it has none, then
// the name of the sender, its title and its text, over a line of sea. A critical one is
// printed with red lines and a red seal.
Item {
    id: card

    // The notification to show; null until the surface hands it over.
    property var notification: null

    readonly property bool critical: notification?.urgency === NotificationUrgency.Critical
    readonly property string picture: notification ? Notifications.picture(notification) : ""

    // The sheet stands `pad` inside the card, which leaves room for its shadow.
    readonly property int pad: 8

    implicitWidth: 420
    implicitHeight: Math.max(texts.implicitHeight, 40) + 44 + 2 * pad

    Paper {
        id: sheet
        anchors.fill: parent
        pad: card.pad
        sky: 0.5
        line: card.critical ? Theme.seal : Theme.indigo
    }

    Item {
        x: card.pad + 6
        y: parent.height - card.pad - 6 - height
        width: parent.width - 2 * x
        height: 15
        clip: true

        Swell {
            width: parent.width
            height: parent.height + 4
            period: 46
            rise: 7
            lead: 12
            fills: card.critical ? [Theme.foam, Theme.seal, Theme.sealDeep] : [Theme.foam, Theme.indigo, Theme.blue]
            step: [4, 5]
            clawed: false
            crown: 2
        }
    }

    Seal {
        x: card.pad + 20
        y: card.pad + 18
        size: 36
        visible: card.picture === ""
        character: card.critical ? "急" : "報"
        tint: card.critical ? Theme.seal : Theme.indigo
    }

    IconImage {
        x: card.pad + 20
        y: card.pad + 18
        implicitSize: 36
        visible: card.picture !== ""
        source: card.picture
    }

    Column {
        id: texts
        x: card.pad + 70
        y: card.pad + 14
        width: parent.width - x - card.pad - 18
        spacing: 2

        Text {
            width: parent.width
            elide: Text.ElideRight
            textFormat: Text.PlainText
            text: card.notification?.appName ?? ""
            visible: text !== ""
            font.family: Theme.labelFont
            font.pixelSize: 11
            font.weight: Font.Bold
            font.letterSpacing: 2
            font.capitalization: Font.AllUppercase
            color: card.critical ? Theme.seal : Theme.textDim
        }

        Text {
            width: parent.width
            elide: Text.ElideRight
            textFormat: Text.PlainText
            text: card.notification?.summary ?? ""
            font.family: Theme.labelFont
            font.pixelSize: 16
            font.weight: Font.Bold
            color: card.critical ? Theme.sealDeep : Theme.ink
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
            color: Theme.textDim
        }
    }
}
