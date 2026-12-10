import QtQuick
import qs.services.notifications
import "Vine.js" as Vine

// The bell of the bar: a bellflower, pale and hollow while all is seen, that takes the colour
// of the blossoms when notifications were closed unseen, with their count. A click shows or
// hides the history.
Item {
    id: bell

    readonly property bool lit: Notifications.unseen > 0

    implicitWidth: row.implicitWidth
    implicitHeight: Theme.panelHeight

    Row {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        spacing: 1

        Canvas {
            id: flower
            anchors.verticalCenter: parent.verticalCenter
            width: 22
            height: 24

            property bool lit: bell.lit
            onLitChanged: requestPaint()

            Connections {
                target: Theme
                function onPaletteChanged() {
                    flower.requestPaint();
                }
            }

            onPaint: {
                const ctx = getContext("2d");
                ctx.reset();
                if (lit)
                    Vine.bellflower(ctx, width / 2, height / 2, Theme.petal, Qt.rgba(0, 0, 0, 0.5), Theme.petalDeep, Theme.heart, Theme.stem, Theme.leaf, Theme.leafDeep);
                else
                    Vine.bellflower(ctx, width / 2, height / 2, Theme.faded(Theme.leaf, 0.22), Theme.faded(Theme.stemDeep, 0.8), Theme.faded(Theme.stemDeep, 0.5), Theme.faded(Theme.stemDeep, 0.8), Theme.stemDeep, Theme.leafDeep, Theme.leafShade);
            }
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 1
            visible: bell.lit
            text: Notifications.unseen
            font.family: Theme.valueFont
            font.pixelSize: 14
            color: Theme.petal
        }
    }

    MouseArea {
        anchors.fill: parent
        anchors.margins: -4
        onClicked: Notifications.historyOpen = !Notifications.historyOpen
    }
}
