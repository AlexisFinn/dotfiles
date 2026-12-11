import QtQuick
import qs.services.notifications

// The bell of the bar: a seal that turns red when notifications were closed unseen, with
// their count. A click shows or hides the history.
Item {
    implicitWidth: row.implicitWidth
    implicitHeight: 26

    Row {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        spacing: 5

        Seal {
            anchors.verticalCenter: parent.verticalCenter
            size: 20
            character: "報"
            tint: Notifications.unseen > 0 ? Theme.seal : Theme.faded(Theme.textDim, 0.55)
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: Notifications.unseen > 0
            text: Notifications.unseen
            font.family: Theme.valueFont
            font.pixelSize: 14
            font.weight: Font.Bold
            color: Theme.seal
        }
    }

    MouseArea {
        anchors.fill: parent
        anchors.margins: -4
        onClicked: Notifications.historyOpen = !Notifications.historyOpen
    }
}
