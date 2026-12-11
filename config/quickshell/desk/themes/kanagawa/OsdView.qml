import QtQuick
import qs.services.osd

// The on-screen display as a strip of print paper: the name of the device over its level, and
// a channel where the sea runs as far as the level, a ball of foam at its head. A muted device
// leaves the channel dry and its reading red; a boosted one runs red.
Item {
    id: view

    readonly property real level: Osd.muted ? 0 : Math.max(0, Math.min(1, Osd.level))
    readonly property bool boosted: !Osd.muted && Osd.level > 1.005

    implicitWidth: pane.width + 16
    implicitHeight: pane.height + 16

    Panel {
        id: pane
        anchors.centerIn: parent
        implicitHeight: 54
        padding: 20

        Column {
            anchors.verticalCenter: parent.verticalCenter
            // Wide enough for any reading, so that the pane keeps its width.
            width: 60

            Text {
                text: Osd.kind === "microphone" ? "micro" : "volume"
                font.family: Theme.labelFont
                font.pixelSize: 12
                font.italic: true
                color: Theme.textDim
            }

            Text {
                text: Osd.muted ? "coupé" : Math.round(Osd.level * 100) + " %"
                font.family: Theme.valueFont
                font.pixelSize: 15
                font.weight: Font.Bold
                color: Osd.muted || view.boosted ? Theme.seal : Theme.ink
            }
        }

        Item {
            anchors.verticalCenter: parent.verticalCenter
            width: 210
            height: 16

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                height: 8
                color: Theme.faded(Theme.pale, 0.5)
                border.width: 1
                border.color: Theme.indigo
            }

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: head.x + head.width / 2
                height: 8
                color: view.boosted ? Theme.seal : Theme.indigo
            }

            Rectangle {
                id: head
                anchors.verticalCenter: parent.verticalCenter
                x: view.level * (parent.width - width)
                width: 16
                height: 16
                radius: 8
                color: Theme.foam
                border.width: 1.5
                border.color: view.boosted ? Theme.sealDeep : Theme.ink
            }
        }
    }
}
