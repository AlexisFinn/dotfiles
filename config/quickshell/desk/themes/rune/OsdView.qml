import QtQuick
import qs.services.osd

// The on-screen display as a small slab: the rune of a gauge alight with the level, and a vein
// of light as long as it. A muted device turns it red.
Item {
    implicitWidth: slab.width + 28
    implicitHeight: slab.height + 26

    Slab {
        id: slab
        anchors.centerIn: parent
        seed: 9
        padding: 18

        RuneGauge {
            label: Osd.kind === "microphone" ? "micro" : "volume"
            fraction: Osd.muted ? 0 : Osd.level
            // A gauge turns red from `alertAbove`: at once when muted, never otherwise.
            alertAbove: Osd.muted ? 0 : 2
            value: Osd.muted ? "coupé" : Math.round(Osd.level * 100) + " %"
        }

        Item {
            width: 170
            height: parent.height

            Rectangle {
                id: groove
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                height: 5
                radius: 2.5
                color: Theme.faded(Theme.stoneDeep, 0.95)
                border.width: 1
                border.color: Theme.faded(Theme.stoneLight, 0.3)
            }

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: groove.width * Math.min(Osd.muted ? 0 : Osd.level, 1)
                height: 3
                radius: 1.5
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: Theme.runeDeep }
                    GradientStop { position: 1; color: Theme.runeCore }
                }
            }
        }
    }
}
