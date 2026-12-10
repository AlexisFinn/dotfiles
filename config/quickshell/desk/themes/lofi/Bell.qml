import QtQuick
import qs.services.notifications

// The bell of the bar: a bulb that lights up when notifications were closed unseen, with their
// count. A click shows or hides the history.
Item {
    implicitWidth: row.implicitWidth
    implicitHeight: 26

    Row {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        // The bulb's canvas leaves room for its halo, which may spill under the count.
        spacing: -4

        Bulb {
            anchors.verticalCenter: parent.verticalCenter
            stage: Notifications.unseen > 0 ? 2 : 1
            halo: true
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 1
            visible: Notifications.unseen > 0
            rightPadding: 4
            text: Notifications.unseen
            font.family: Theme.valueFont
            font.pixelSize: 14
            color: Theme.glow
        }
    }

    MouseArea {
        anchors.fill: parent
        anchors.margins: -4
        onClicked: Notifications.historyOpen = !Notifications.historyOpen
    }
}
