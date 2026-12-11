import QtQuick
import qs.services.notifications

// The bell of the bar: a card that lies face down, and turns up with their count when
// notifications were closed unseen. A click shows or hides the history.
Item {
    readonly property bool rung: Notifications.unseen > 0

    implicitWidth: 20
    implicitHeight: 26

    Rectangle {
        anchors.centerIn: parent
        width: 18
        height: 24
        radius: 3
        color: parent.rung ? Theme.card : Theme.back
        border.width: 1
        border.color: parent.rung ? Theme.gum : Theme.backLight

        Text {
            anchors.centerIn: parent
            text: parent.parent.rung ? Notifications.unseen : "★"
            font.family: parent.parent.rung ? Theme.valueFont : Theme.suitFont
            font.pixelSize: parent.parent.rung ? 13 : 10
            font.weight: Font.Bold
            color: parent.parent.rung ? Theme.red : Theme.faded(Theme.gum, 0.8)
        }
    }

    MouseArea {
        anchors.fill: parent
        anchors.margins: -4
        onClicked: Notifications.historyOpen = !Notifications.historyOpen
    }
}
