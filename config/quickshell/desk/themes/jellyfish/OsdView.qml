import QtQuick
import qs.services.osd

// The on-screen display as a housing of the suit: a reserve of notches that light up one by one
// with the level, under the name of the device and its reading. A muted device leaves every
// notch dark and its reading red; a boosted one turns red.
Item {
    implicitWidth: housing.width + 24
    implicitHeight: housing.height + 24

    Panel {
        id: housing
        anchors.centerIn: parent
        implicitHeight: 46
        padding: 20

        ReserveGauge {
            anchors.verticalCenter: parent.verticalCenter
            height: 36
            count: 20
            notch: 9
            label: Osd.kind === "microphone" ? "micro" : "volume"
            fraction: Osd.muted ? 0 : Osd.level
            // Red from `alertAbove`: at once when muted, above the full level otherwise.
            alertAbove: Osd.muted ? 0 : 1.005
            value: Osd.muted ? "coupé" : Math.round(Osd.level * 100) + " %"
        }
    }
}
