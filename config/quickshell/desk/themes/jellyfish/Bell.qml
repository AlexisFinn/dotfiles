import QtQuick
import qs.services.notifications

// The bell of the bar: a signal lamp of the suit, a cream ring about a dark lens, which lights
// up pink beside their count when notifications were closed unseen. A click shows or hides the
// history.
Item {
    id: bell

    implicitWidth: row.implicitWidth
    implicitHeight: Theme.panelHeight

    readonly property bool ringing: Notifications.unseen > 0

    Row {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        spacing: 5

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 14
            height: 14
            radius: 7
            color: Theme.hollow
            border.width: 1
            border.color: Theme.faded(Theme.cream, bell.ringing ? 0.9 : 0.55)

            Rectangle {
                anchors.centerIn: parent
                width: 6
                height: 6
                radius: 3
                color: bell.ringing ? Theme.pink : Theme.suitLight
            }
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: bell.ringing
            text: Notifications.unseen
            font.family: Theme.valueFont
            font.pixelSize: 12
            font.weight: Font.DemiBold
            color: Theme.pink
        }
    }

    MouseArea {
        anchors.fill: parent
        anchors.margins: -4
        onClicked: Notifications.historyOpen = !Notifications.historyOpen
    }
}
