import QtQuick
import Quickshell.Services.Notifications
import Quickshell.Widgets
import qs.services.notifications

// A notification as a housing of the suit: the picture of its sender or a jellyfish in a dark
// recess, the name of the sender written small, its title and its text, beside a stroke in the
// colours of the jellyfish. A critical one is outlined in red, with a red stroke and a red
// jellyfish.
Item {
    id: card

    // The notification to show; null until the surface hands it over.
    property var notification: null

    readonly property bool critical: notification?.urgency === NotificationUrgency.Critical
    readonly property string picture: notification ? Notifications.picture(notification) : ""

    implicitWidth: 420
    implicitHeight: Math.max(texts.implicitHeight, 44) + 24

    Casing {
        anchors.fill: parent
        cut: 9
        hatches: 4
        rim: card.critical ? Theme.alert : Theme.faded(Theme.cream, 0.75)
    }

    SpectrumBar {
        x: 1
        y: 14
        width: 3
        height: parent.height - 15
        vertical: true
        visible: !card.critical
    }

    Rectangle {
        x: 1
        y: 14
        width: 3
        height: parent.height - 15
        visible: card.critical
        color: Theme.alert
    }

    Rectangle {
        id: recess
        x: 16
        y: 12
        width: 44
        height: 44
        color: Theme.hollow
        border.width: 1
        border.color: Theme.suitLight

        Medusa {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 2
            width: 26
            height: 30
            visible: card.picture === ""
            tones: card.critical ? Theme.alertTones : Theme.spectrum
        }

        IconImage {
            anchors.centerIn: parent
            implicitSize: 34
            visible: card.picture !== ""
            source: card.picture
        }
    }

    Column {
        id: texts
        x: 74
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
            font.pixelSize: 10
            font.weight: Font.DemiBold
            font.capitalization: Font.AllUppercase
            font.letterSpacing: 2.2
            color: card.critical ? Theme.alert : Theme.green
        }

        Text {
            width: parent.width
            elide: Text.ElideRight
            textFormat: Text.PlainText
            text: card.notification?.summary ?? ""
            font.family: Theme.labelFont
            font.pixelSize: 15
            font.weight: Font.DemiBold
            color: Theme.cream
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
            color: Theme.faded(Theme.cream, 0.78)
        }
    }
}
