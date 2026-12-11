import QtQuick
import qs.services.osd

// The on-screen display as a ranger board: a fire danger dial whose needle follows the level,
// beside the name of the device and its reading. A muted device turns the needle and the
// reading to ember.
Item {
    implicitWidth: board.width + 16
    implicitHeight: board.height + 16

    Board {
        id: board
        anchors.centerIn: parent
        width: 250
        height: 80
        seed: 11
        country: 20

        DangerDial {
            id: dial
            x: 20
            y: 12
            width: 76
            steps: 50
            fraction: Osd.muted ? 0 : Osd.level
            alerting: Osd.muted
        }

        Column {
            anchors.left: dial.right
            anchors.leftMargin: 20
            y: 12

            Text {
                text: Osd.kind === "microphone" ? "micro" : "volume"
                font.family: Theme.labelFont
                font.pixelSize: 10
                font.weight: Font.Bold
                font.capitalization: Font.AllUppercase
                font.letterSpacing: 2.2
                color: Theme.textDim
            }

            Text {
                text: Osd.muted ? "coupé" : Math.round(Osd.level * 100) + " %"
                font.family: Theme.valueFont
                font.pixelSize: 24
                font.weight: Font.Black
                color: Osd.muted ? Theme.ember : Theme.glow
            }
        }
    }
}
