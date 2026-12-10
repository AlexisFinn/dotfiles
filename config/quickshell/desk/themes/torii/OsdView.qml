import QtQuick
import qs.services.osd

// The on-screen display as a short beam under the snow: a snow stake that the level drifts up,
// and a line of ice as long as it. A muted device turns the stake red.
Item {
    implicitWidth: beam.width + 24
    implicitHeight: beam.height + 22

    Panel {
        id: beam
        anchors.horizontalCenter: parent.horizontalCenter
        y: 13
        seed: 6

        SnowPost {
            // As wide as its longest reading, so that the beam keeps its width.
            width: 92
            label: Osd.kind === "microphone" ? "micro" : "volume"
            fraction: Osd.muted ? 0 : Osd.level
            // The stake turns red from `alertAbove`: at once when muted, never otherwise.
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
                color: Qt.rgba(0, 0, 0, 0.3)
                border.width: 1
                border.color: Theme.faded(Theme.iceDeep, 0.35)
            }

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: groove.width * Math.min(Osd.muted ? 0 : Osd.level, 1)
                height: 3
                radius: 1.5
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: Theme.iceDeep }
                    GradientStop { position: 1; color: Theme.snow }
                }
            }
        }
    }
}
