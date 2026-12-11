import QtQuick
import qs.services.notifications

// The bell of the bar: the cat, asleep in a ball, which opens its eyes when notifications were
// closed unseen, with their count. A click shows or hides the history.
Item {
    implicitWidth: row.implicitWidth
    implicitHeight: Theme.panelHeight

    Row {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        spacing: 2

        Cat {
            anchors.verticalCenter: parent.verticalCenter
            size: 24
            eyes: 1.7
            awake: Notifications.unseen > 0 ? 1 : 0

            Behavior on awake {
                NumberAnimation { duration: 180 }
            }
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: Notifications.unseen > 0
            text: Notifications.unseen
            font.family: Theme.font
            font.pixelSize: 13
            font.weight: Font.Medium
            color: Theme.goldPale
        }
    }

    MouseArea {
        anchors.fill: parent
        anchors.margins: -4
        onClicked: Notifications.historyOpen = !Notifications.historyOpen
    }
}
