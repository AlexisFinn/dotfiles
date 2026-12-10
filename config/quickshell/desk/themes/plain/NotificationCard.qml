import QtQuick
import Quickshell.Services.Notifications
import Quickshell.Widgets
import qs.services.notifications

// A notification as a plain pane: the icon of its sender, its title and its text, with a
// coloured edge when it is critical.
Rectangle {
    id: card

    // The notification to show; null until the surface hands it over.
    property var notification: null

    readonly property bool critical: notification?.urgency === NotificationUrgency.Critical
    readonly property string icon: notification ? Notifications.picture(notification) : ""

    implicitWidth: 400
    implicitHeight: Math.max(texts.implicitHeight, 34) + 24
    radius: 10
    color: Plain.pane
    border.width: 1
    border.color: critical ? Plain.alert : Plain.edge

    IconImage {
        id: picture
        x: 14
        y: 12
        implicitSize: 34
        visible: card.icon !== ""
        source: card.icon
    }

    Column {
        id: texts
        x: picture.visible ? 60 : 16
        y: 12
        width: parent.width - x - 16
        spacing: 3

        Text {
            width: parent.width
            elide: Text.ElideRight
            textFormat: Text.PlainText
            text: card.notification?.summary ?? ""
            font.family: Plain.font
            font.pixelSize: 14
            font.weight: Font.DemiBold
            color: card.critical ? Plain.alert : Plain.foreground
        }

        Text {
            width: parent.width
            visible: text !== ""
            wrapMode: Text.Wrap
            maximumLineCount: 4
            elide: Text.ElideRight
            textFormat: Text.StyledText
            text: card.notification?.body ?? ""
            font.family: Plain.font
            font.pixelSize: 13
            color: Plain.dim
        }
    }
}
