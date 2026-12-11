import QtQuick
import qs.services.osd

// The on-screen display as a small sign: a row of tubes that light up one by one with the
// level, under the name of the device and its reading. A muted device leaves every tube dead
// and its reading red; a boosted one burns red.
Item {
    implicitWidth: sign.width + 24
    implicitHeight: sign.height + 24

    Panel {
        id: sign
        anchors.centerIn: parent
        implicitHeight: 44
        padding: 20
        hung: false

        TubeGauge {
            anchors.verticalCenter: parent.verticalCenter
            count: 20
            segment: 9
            color: Theme.ember
            label: Osd.kind === "microphone" ? "micro" : "volume"
            fraction: Osd.muted ? 0 : Osd.level
            // Red from `alertAbove`: at once when muted, above the full level otherwise.
            alertAbove: Osd.muted ? 0 : 1.005
            value: Osd.muted ? "coupé" : Math.round(Osd.level * 100) + " %"
        }
    }
}
