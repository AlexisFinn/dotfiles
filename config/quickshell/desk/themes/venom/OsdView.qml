import QtQuick
import qs.services.osd

// The on-screen display as a small plate: a band of facets that fill one by one with the
// level, under the name of the device and its reading. A muted device leaves every facet dark
// and its reading red; a boosted one fills in red.
Item {
    implicitWidth: plate.width + 16
    implicitHeight: plate.height + 16

    Panel {
        id: plate
        anchors.centerIn: parent
        implicitHeight: 46
        padding: 22
        cut: 10
        seed: 5

        FacetGauge {
            anchors.verticalCenter: parent.verticalCenter
            count: 24
            facet: 14
            label: Osd.kind === "microphone" ? "micro" : "volume"
            fraction: Osd.muted ? 0 : Osd.level
            // Red from `alertAbove`: at once when muted, above the full level otherwise.
            alertAbove: Osd.muted ? 0 : 1.005
            value: Osd.muted ? "coupé" : Math.round(Osd.level * 100) + " %"
        }
    }
}
