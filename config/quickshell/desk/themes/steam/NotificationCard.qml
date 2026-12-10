import QtQuick
import Quickshell.Services.Notifications
import Quickshell.Widgets
import qs.services.notifications

// A notification as a riveted plate: the picture of its sender behind a porthole, or a bell
// against the lit glass, then the name of the sender beside a pilot lamp, its title and its
// text. A critical one is ringed in red inside a copper bezel, lamp and title red.
Item {
    id: card

    // The notification to show; null until the surface hands it over.
    property var notification: null

    readonly property bool critical: notification?.urgency === NotificationUrgency.Critical
    readonly property string picture: notification ? Notifications.picture(notification) : ""
    readonly property color signal: critical ? Theme.alert : Theme.glow

    // The plate stands `pad` inside the card, which leaves room for its shadow.
    readonly property int pad: 6

    implicitWidth: 420
    implicitHeight: Math.max(texts.implicitHeight, porthole.height) + 30 + 2 * pad

    Plate {
        anchors.fill: parent
        anchors.margins: card.pad
        alarm: card.critical
        pitch: 100
    }

    Porthole {
        id: porthole
        x: card.pad + 17
        y: card.pad + 15
        tint: card.signal
        level: card.picture === "" ? (card.critical ? 1 : 0.7) : 0

        IconImage {
            anchors.centerIn: parent
            implicitSize: 28
            visible: card.picture !== ""
            source: card.picture
        }

        Chime {
            anchors.centerIn: parent
            width: 24
            height: 24
            visible: card.picture === ""
            light: Theme.engraved
            dark: Theme.engraved
            outline: Theme.engraved
        }
    }

    Column {
        id: texts
        x: porthole.x + porthole.width + 14
        y: card.pad + 14
        width: parent.width - x - card.pad - 20
        spacing: 2

        Row {
            width: parent.width
            spacing: 7

            Lamp {
                id: lamp
                anchors.verticalCenter: parent.verticalCenter
                tint: card.signal
                level: card.critical ? 1 : 0.45
            }

            Text {
                width: parent.width - lamp.width - parent.spacing
                elide: Text.ElideRight
                textFormat: Text.PlainText
                text: card.notification?.appName ?? ""
                font.family: Theme.labelFont
                font.pixelSize: 12
                font.letterSpacing: 1.8
                color: Theme.brassLight
            }
        }

        Text {
            width: parent.width
            elide: Text.ElideRight
            textFormat: Text.PlainText
            text: card.notification?.summary ?? ""
            font.family: Theme.labelFont
            font.pixelSize: 17
            font.letterSpacing: 0.6
            font.bold: true
            color: card.critical ? Theme.alert : Theme.gilt
            style: Text.Raised
            styleColor: Qt.rgba(0, 0, 0, 0.8)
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
            color: Theme.cream
        }
    }
}
