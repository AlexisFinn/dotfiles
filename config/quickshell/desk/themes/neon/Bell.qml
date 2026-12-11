import QtQuick
import qs.services.notifications

// The bell of the bar: a lamp of pink tube, a ring over a short bar, dead until notifications
// were closed unseen; it then lights up beside their count. A click shows or hides the history.
Item {
    id: bell

    implicitWidth: row.implicitWidth
    implicitHeight: Theme.panelHeight

    readonly property bool ringing: Notifications.unseen > 0

    Row {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        spacing: 7

        Item {
            anchors.verticalCenter: parent.verticalCenter
            width: 14
            height: 19

            TubeFrame {
                width: 14
                height: 14
                radius: 7
                girth: 1.6
                color: Theme.rose
                lit: bell.ringing ? 1 : 0
            }

            Tube {
                x: 3
                y: 17
                width: 8
                height: 2
                color: Theme.rose
                lit: bell.ringing ? 1 : 0
            }
        }

        NeonText {
            anchors.verticalCenter: parent.verticalCenter
            visible: bell.ringing
            text: Notifications.unseen
            color: Theme.rose
            font.pixelSize: 13
        }
    }

    MouseArea {
        anchors.fill: parent
        anchors.margins: -4
        onClicked: Notifications.historyOpen = !Notifications.historyOpen
    }
}
