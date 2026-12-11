import QtQuick
import qs.services.osd

// The on-screen display as a cartouche of the chart: a moon that waxes with the level, and a
// graduated rule along which a shining star stands at the level. A muted device turns red.
Item {
    id: view

    readonly property real level: Osd.muted ? 0 : Math.min(Osd.level, 1)
    readonly property color tone: Osd.muted ? Theme.alert : Theme.goldPale

    implicitWidth: plate.width + 8
    implicitHeight: plate.height + 8

    Panel {
        id: plate
        x: 4
        y: 4
        padding: 18
        spacing: 16

        MoonGauge {
            // As wide as its longest reading, so that the cartouche keeps its width.
            width: 96
            label: Osd.kind === "microphone" ? "micro" : "volume"
            fraction: view.level
            // The moon turns red from `alertAbove`: at once when muted, never otherwise.
            alertAbove: Osd.muted ? 0 : 2
            value: Osd.muted ? "coupé" : Math.round(Osd.level * 100) + " %"
        }

        Item {
            id: rule
            width: 180
            height: parent.height

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                height: 1
                color: Theme.faded(Theme.gold, 0.4)
            }

            Repeater {
                model: 11

                Rectangle {
                    required property int index
                    x: Math.round(index * (rule.width - 1) / 10)
                    y: rule.height / 2
                    width: 1
                    height: index % 5 === 0 ? 6 : 3
                    color: Theme.faded(Theme.gold, 0.6)
                }
            }

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width * view.level
                height: 1
                color: view.tone
            }

            Star {
                x: rule.width * view.level - width / 2
                anchors.verticalCenter: parent.verticalCenter
                width: 22
                bright: true
                tone: view.tone
            }
        }
    }
}
