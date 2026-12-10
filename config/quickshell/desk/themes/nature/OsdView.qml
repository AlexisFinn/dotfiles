import QtQuick
import qs.services.osd

// The on-screen display as a pane of the bar: a wreath grown to the level, and a stem as long
// as it with a bud at its tip. A muted device bares the stem and opens a red flower on the
// wreath.
Item {
    id: osd

    readonly property real level: Osd.muted ? 0 : Math.min(Math.max(Osd.level, 0), 1)

    // The pane stands inside the display, which leaves room for its shadow.
    implicitWidth: pane.width + 16
    implicitHeight: pane.height + 16

    Panel {
        id: pane
        anchors.centerIn: parent
        height: 52
        padding: 20

        // Of a steady width, whatever the wreath reads.
        Item {
            width: 98
            height: parent.height

            Wreath {
                anchors.verticalCenter: parent.verticalCenter
                label: Osd.kind === "microphone" ? "micro" : "volume"
                fraction: osd.level
                // A wreath turns red from `alertAbove`: at once when muted, never otherwise.
                alertAbove: Osd.muted ? 0 : 2
                value: Osd.muted ? "coupé" : Math.round(Osd.level * 100) + " %"
            }
        }

        Item {
            width: 170
            height: parent.height

            Rectangle {
                id: track
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                height: 1
                color: Theme.faded(Theme.leaf, 0.3)
            }

            Repeater {
                model: 5

                Rectangle {
                    required property int index
                    x: track.width * index / 4 - 1
                    anchors.verticalCenter: parent.verticalCenter
                    width: 2
                    height: 2
                    radius: 1
                    color: Theme.faded(Theme.leaf, 0.5)
                }
            }

            Rectangle {
                id: stem
                anchors.verticalCenter: parent.verticalCenter
                width: track.width * osd.level
                height: 2
                radius: 1
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: Theme.leafDeep }
                    GradientStop { position: 1; color: Theme.stem }
                }
            }

            Rectangle {
                x: stem.width - 3.5
                anchors.verticalCenter: parent.verticalCenter
                width: 7
                height: 7
                radius: 3.5
                color: Osd.muted ? Theme.alert : Theme.petal
                border.width: 1
                border.color: Theme.faded(Theme.ink, 0.7)
            }
        }
    }
}
