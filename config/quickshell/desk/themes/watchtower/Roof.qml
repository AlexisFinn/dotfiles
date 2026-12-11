import QtQuick
import "Watch.js" as Watch

// The pagoda roof of a lookout cabin, as wide as it is given: its eaves turn up at the tips and
// a finial stands on its peak. With `ridge` set, the slopes come down from the two ends of a
// level ridge that long, as on a long cabin seen from the side. Its lower edge lies along the
// bottom of the item.
Canvas {
    id: root

    // How tall the finial stands above the peak, and how far the tips turn up.
    property real spire: height * 0.3
    property real lift: height * 0.09
    property real ridge: 0
    property color tone: Theme.night
    property color light: Theme.rim

    onWidthChanged: requestPaint()
    onToneChanged: requestPaint()
    onLightChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        Watch.roof(ctx, width / 2, spire + 1, width / 2 - 1, ridge / 2, height - spire - 2, lift, spire, tone, light);
    }
}
