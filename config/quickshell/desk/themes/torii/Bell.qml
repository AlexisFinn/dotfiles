import QtQuick
import qs.services.notifications
import "Torii.js" as Torii

// The bell of the bar: a shrine bell under a cap of snow, which turns crimson when
// notifications were closed unseen, with their count. A click shows or hides the history.
Item {
    implicitWidth: row.implicitWidth
    implicitHeight: Theme.panelHeight

    Row {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        spacing: 3

        Canvas {
            id: bell
            anchors.verticalCenter: parent.verticalCenter
            width: 22
            height: 28

            readonly property bool lit: Notifications.unseen > 0
            onLitChanged: requestPaint()

            Connections {
                target: Theme
                function onPaletteChanged() {
                    bell.requestPaint();
                }
            }

            onPaint: {
                const ctx = getContext("2d");
                ctx.reset();
                Torii.bell(ctx, width / 2, 1, 1.18, lit ? {
                    body: Theme.crimson,
                    light: Theme.blush,
                    deep: Theme.crimsonDeep
                } : {
                    body: Theme.iceDeep,
                    light: Theme.ice,
                    deep: Theme.iceShade
                }, Theme.snow);
            }
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: bell.lit
            text: Notifications.unseen
            font.family: Theme.valueFont
            font.pixelSize: 14
            color: Theme.blush
        }
    }

    MouseArea {
        anchors.fill: parent
        anchors.margins: -4
        onClicked: Notifications.historyOpen = !Notifications.historyOpen
    }
}
