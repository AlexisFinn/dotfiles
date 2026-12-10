import QtQuick
import Quickshell.Services.Notifications
import Quickshell.Widgets
import qs.services.notifications
import "Torii.js" as Torii

// A notification as a board under the snow: the picture of its sender or a cluster of blossom,
// the name of the sender written small, its title and its text. A critical one is rimmed in
// red, and its title lies on a stroke of red ink.
Item {
    id: card

    // The notification to show; null until the surface hands it over.
    property var notification: null

    readonly property bool critical: notification?.urgency === NotificationUrgency.Critical
    readonly property string picture: notification ? Notifications.picture(notification) : ""
    readonly property var alertTones: ({
            deep: Theme.alertDeep,
            mid: Theme.alert,
            pale: Qt.lighter(Theme.alert, 1.3)
        })

    implicitWidth: 420
    implicitHeight: board.y + board.height + 6

    Board {
        id: board
        x: 8
        y: rise + 3
        width: parent.width - 2 * x
        height: Math.max(texts.implicitHeight, 38) + 26
        seed: ((card.notification?.id ?? 1) % 11) + 2
        depth: 6
        tone: Theme.pane
        rim: card.critical ? Theme.faded(Theme.alert, 0.85) : Theme.faded(Theme.iceDeep, 0.45)

        Blossom {
            x: 17
            y: 15
            width: 32
            height: 32
            visible: card.picture === ""
            stage: 2
            seed: 4
            tones: card.critical ? card.alertTones : Theme.blossom
        }

        IconImage {
            x: 16
            y: 14
            implicitSize: 36
            visible: card.picture !== ""
            source: card.picture
        }

        Column {
            id: texts
            x: 66
            y: 12
            width: parent.width - x - 20
            spacing: 2

            Text {
                width: parent.width
                elide: Text.ElideRight
                textFormat: Text.PlainText
                text: card.notification?.appName ?? ""
                visible: text !== ""
                font.family: Theme.labelFont
                font.pixelSize: 10
                font.capitalization: Font.AllUppercase
                font.letterSpacing: 2.4
                color: card.critical ? Theme.alert : Theme.blush
                opacity: 0.85
            }

            Item {
                width: parent.width
                height: title.implicitHeight

                // The stroke of ink runs a little past both ends of the title.
                Canvas {
                    x: -12
                    y: -2
                    width: Math.min(title.implicitWidth + 44, parent.width + 18)
                    height: parent.height + 4
                    visible: card.critical
                    opacity: 0.9

                    onVisibleChanged: requestPaint()
                    onWidthChanged: requestPaint()

                    onPaint: {
                        const ctx = getContext("2d");
                        ctx.reset();
                        Torii.brush(ctx, 0, 1, width, height - 2, Theme.alertDeep, 3);
                    }
                }

                Text {
                    id: title
                    width: parent.width
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                    text: card.notification?.summary ?? ""
                    font.family: Theme.labelFont
                    font.pixelSize: 15
                    font.weight: Font.DemiBold
                    color: Theme.snow
                }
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
                color: Theme.text
                opacity: 0.86
            }
        }
    }
}
