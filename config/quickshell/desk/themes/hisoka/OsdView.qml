import QtQuick
import qs.services.osd

// The on-screen display as a slab of night: the name of the device over its level, and a
// strand of gum stretched from one pin towards another as far as the level. A muted device
// lets go of the gum and reads red; a boosted one stretches a red strand.
Item {
    id: view

    readonly property real level: Osd.muted ? 0 : Math.max(0, Math.min(1, Osd.level))
    readonly property bool boosted: !Osd.muted && Osd.level > 1.005

    implicitWidth: pane.width + 16
    implicitHeight: pane.height + 16

    Panel {
        id: pane
        anchors.centerIn: parent
        implicitHeight: 52
        padding: 20

        Column {
            anchors.verticalCenter: parent.verticalCenter
            // Wide enough for any reading, so that the pane keeps its width.
            width: 60

            Text {
                text: Osd.kind === "microphone" ? "micro" : "volume"
                font.family: Theme.labelFont
                font.pixelSize: 11
                font.weight: Font.Medium
                color: Theme.textDim
            }

            Text {
                text: Osd.muted ? "coupé" : Math.round(Osd.level * 100) + " %"
                font.family: Theme.valueFont
                font.pixelSize: 16
                font.weight: Font.Bold
                color: Osd.muted || view.boosted ? Theme.red : Theme.text
            }
        }

        Item {
            anchors.verticalCenter: parent.verticalCenter
            width: 210
            height: 14

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                height: 2
                radius: 1
                color: Theme.stone
            }

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                x: parent.width - width
                width: 6
                height: 6
                radius: 3
                color: Theme.textDim
            }

            Gum {
                anchors.verticalCenter: parent.verticalCenter
                visible: !Osd.muted
                width: Math.max(height, view.level * parent.width)
                height: 12
                tint: view.boosted ? Theme.red : Theme.gum
                deep: view.boosted ? Qt.darker(Theme.red, 1.4) : Theme.gumDeep
            }
        }
    }
}
