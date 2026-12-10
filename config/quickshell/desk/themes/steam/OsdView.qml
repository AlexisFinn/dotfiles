import QtQuick
import qs.services.osd

// The on-screen display as a small console: a pressure gauge whose hand follows the level,
// with the name of the device and its reading, beside a sight glass filled as far. A muted
// device empties the glass and turns the gauge red, as does a level above the full scale.
Item {
    implicitWidth: console_.width + 12
    implicitHeight: console_.height + 12

    Console {
        id: console_
        anchors.centerIn: parent
        height: 64
        padding: 18
        flangeLeft: false
        flangeRight: false

        Dial {
            anchors.verticalCenter: parent.verticalCenter
            diameter: 48
            label: Osd.kind === "microphone" ? "Micro" : "Volume"
            fraction: Osd.muted ? 0 : Osd.level
            alertAbove: Osd.muted ? 0 : 1
            value: Osd.muted ? "coupé" : Math.round(Osd.level * 100) + " %"
        }

        SightGlass {
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 2
            fraction: Osd.muted ? 0 : Osd.level
        }
    }
}
