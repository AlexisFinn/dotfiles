import QtQuick
import qs.services.notifications

// The bell of the bar: a brass station bell whose clapper is a lamp. When notifications were
// closed unseen the lamp lights up and a Nixie tube shows their count. A click shows or hides
// the history.
Item {
    id: root

    readonly property bool rung: Notifications.unseen > 0

    implicitWidth: row.implicitWidth
    implicitHeight: 25

    Row {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        spacing: 5

        Item {
            anchors.verticalCenter: parent.verticalCenter
            width: 22
            height: 22

            Chime {
                anchors.fill: parent
                clapper: false
                opacity: root.rung ? 1 : 0.75
            }

            Lamp {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 15
                width: 7
                height: 7
                level: root.rung ? 1 : 0
            }
        }

        Row {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.rung
            spacing: 2

            Repeater {
                model: root.rung ? String(Notifications.unseen).split("") : []

                Nixie {
                    required property string modelData
                    character: modelData
                }
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        anchors.margins: -4
        onClicked: Notifications.historyOpen = !Notifications.historyOpen
    }
}
