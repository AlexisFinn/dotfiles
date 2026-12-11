import QtQuick
import qs.services.notifications

// The bell of the bar: a signal lantern, dark until notifications were closed unseen; its glass
// then lights up beside their count. A click shows or hides the history.
Item {
    id: root

    readonly property bool lit: Notifications.unseen > 0

    implicitWidth: row.implicitWidth
    implicitHeight: Theme.panelHeight

    Row {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        spacing: 5

        Item {
            anchors.verticalCenter: parent.verticalCenter
            width: 14
            height: 20

            // The ring, the cap, the glass between two uprights, and the base.
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 6
                height: 6
                radius: 3
                color: "transparent"
                border.width: 1.5
                border.color: Theme.textDim
            }

            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 4
                width: 12
                height: 3
                radius: 1
                color: Theme.textDim
            }

            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 7
                width: 10
                height: 10
                color: root.lit ? Theme.glow : Theme.night
                border.width: 1
                border.color: root.lit ? Theme.glowPale : Theme.textDim
            }

            Rectangle {
                y: 17
                width: 14
                height: 3
                radius: 1
                color: Theme.textDim
            }
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.lit
            text: Notifications.unseen
            font.family: Theme.valueFont
            font.pixelSize: 13
            font.weight: Font.Bold
            color: Theme.glow
        }
    }

    MouseArea {
        anchors.fill: parent
        anchors.margins: -4
        onClicked: Notifications.historyOpen = !Notifications.historyOpen
    }
}
