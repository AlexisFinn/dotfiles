import QtQuick
import Quickshell.Services.Notifications
import Quickshell.Widgets
import qs.services.notifications

// A notification as a card lit from its left by a lamp: the picture of its sender, or a glowing
// bulb when it has none, then the name of the sender, its title and its text. A critical one
// is lit and ringed in red.
Item {
    id: card

    // The notification to show; null until the surface hands it over.
    property var notification: null

    readonly property bool critical: notification?.urgency === NotificationUrgency.Critical
    readonly property string picture: notification ? Notifications.picture(notification) : ""
    readonly property color tint: critical ? Theme.alert : Theme.glow

    // The pane stands `pad` inside the card, which leaves room for its shadow and its halo.
    readonly property int pad: 10
    // The middle of the picture, where the lamp stands.
    readonly property real lampX: pad + 36
    readonly property real lampY: pad + 34

    implicitWidth: 420
    implicitHeight: Math.max(texts.implicitHeight, 40) + 28 + 2 * pad

    Sheet {
        anchors.fill: parent
        pad: card.pad
        lampX: card.lampX
        lampY: card.lampY
        reach: 170
        wash: card.critical ? 0.3 : 0.2
        tint: card.critical ? Theme.alertDeep : Theme.glowDeep
        ringed: card.critical
    }

    Bulb {
        x: card.lampX - width / 2
        y: card.lampY - height / 2
        width: 52
        height: 52
        visible: card.picture === ""
        stage: 2
        halo: true
        radius: 8
        tint: card.tint
        tintDeep: card.critical ? Theme.alertDeep : Theme.glowDeep
    }

    IconImage {
        x: card.lampX - 18
        y: card.lampY - 18
        implicitSize: 36
        visible: card.picture !== ""
        source: card.picture
    }

    Column {
        id: texts
        x: card.pad + 70
        y: card.pad + 14
        width: parent.width - x - card.pad - 18
        spacing: 3

        Text {
            width: parent.width
            elide: Text.ElideRight
            textFormat: Text.PlainText
            text: card.notification?.appName ?? ""
            visible: text !== ""
            font.family: Theme.labelFont
            font.pixelSize: 11
            font.weight: Font.Medium
            font.letterSpacing: 1.5
            color: card.critical ? Theme.alert : Theme.dusk
            opacity: 0.85
        }

        Text {
            width: parent.width
            elide: Text.ElideRight
            textFormat: Text.PlainText
            text: card.notification?.summary ?? ""
            font.family: Theme.labelFont
            font.pixelSize: 15
            font.weight: Font.Bold
            color: card.critical ? Qt.lighter(Theme.alert, 1.15) : Theme.text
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
            color: Theme.faded(Theme.text, 0.84)
        }
    }
}
