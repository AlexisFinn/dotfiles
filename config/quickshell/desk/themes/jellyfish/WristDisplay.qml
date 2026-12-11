import QtQuick
import qs.core

// The clock as the display strapped to the wrist of the suit: a housing between the two ends of
// its strap, with the time on a dark screen and the date beside it.
Item {
    id: root

    implicitWidth: body.width + 2 * strap
    implicitHeight: Theme.panelHeight

    readonly property int strap: 14

    // The ends of the strap, each with its two rows of stitches.
    Repeater {
        model: 2

        Rectangle {
            id: end
            required property int index
            x: index === 0 ? 0 : root.width - width
            y: 6
            width: root.strap + 6
            height: root.height - 12
            color: Theme.suitShade
            border.width: 1
            border.color: Theme.faded(Theme.cream, 0.55)

            Repeater {
                model: 2

                Rectangle {
                    required property int index
                    x: end.index === 0 ? 4 + 4 * index : end.width - 5 - 4 * index
                    y: 4
                    width: 1
                    height: end.height - 8
                    color: Theme.faded(Theme.cream, 0.3)
                }
            }
        }
    }

    Casing {
        id: body
        x: root.strap
        width: row.implicitWidth + 20
        height: parent.height

        Row {
            id: row
            anchors.centerIn: parent
            spacing: 10

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: time.implicitWidth + 16
                height: 22
                color: Theme.hollow
                border.width: 1
                border.color: Theme.suitLight

                Text {
                    id: time
                    anchors.centerIn: parent
                    text: Qt.formatDateTime(Clock.now, "HH:mm")
                    font.family: Theme.valueFont
                    font.pixelSize: 16
                    font.weight: Font.Bold
                    color: Theme.cream
                }

                SpectrumBar {
                    x: 3
                    y: parent.height - 3
                    width: parent.width - 6
                    height: 1
                }
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: Clock.locale.toString(Clock.now, "ddd d MMM")
                font.family: Theme.labelFont
                font.pixelSize: 12
                font.capitalization: Font.AllUppercase
                font.letterSpacing: 1
                color: Theme.textDim
            }
        }
    }
}
