import QtQuick
import qs.services.notifications

// The bell of the bar: a cut stone, dark until notifications were closed unseen; it then
// turns red beside their count. A click shows or hides the history.
Item {
    id: bell

    implicitWidth: row.implicitWidth
    implicitHeight: Theme.panelHeight

    readonly property bool ringing: Notifications.unseen > 0

    Row {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        spacing: 6

        Shard {
            anchors.verticalCenter: parent.verticalCenter
            family: bell.ringing ? "red" : "dead"
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: bell.ringing
            text: Notifications.unseen
            font.family: Theme.titleFont
            font.pixelSize: 12
            font.weight: Font.Bold
            color: Theme.salmon
        }
    }

    MouseArea {
        anchors.fill: parent
        anchors.margins: -4
        onClicked: Notifications.historyOpen = !Notifications.historyOpen
    }
}
