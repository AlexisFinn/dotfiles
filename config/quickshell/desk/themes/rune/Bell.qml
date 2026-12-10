import QtQuick
import qs.services.notifications

// The bell of the bar: a rune that lights up when notifications were closed unseen, with their
// count. A click shows or hides the history.
Item {
    implicitWidth: row.implicitWidth
    implicitHeight: Theme.panelHeight

    Row {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        spacing: 2

        Glyph {
            anchors.verticalCenter: parent.verticalCenter
            width: 22
            height: 22
            stroke: 1.8
            lit: Notifications.unseen > 0 ? 1 : 0
            halo: Notifications.unseen > 0 ? 4 : 0
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: Notifications.unseen > 0
            text: Notifications.unseen
            font.family: Theme.valueFont
            font.pixelSize: 14
            color: Theme.runeCore
        }
    }

    MouseArea {
        anchors.fill: parent
        anchors.margins: -4
        onClicked: Notifications.historyOpen = !Notifications.historyOpen
    }
}
