import QtQuick
import "Shards.js" as Shards

// The two sides of the open mouth: a narrow band of dark throat facets down each edge.
Canvas {
    id: root

    property int depth: 12

    Connections {
        target: Theme
        function onPaletteChanged() {
            root.requestPaint();
        }
    }

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        const tones = [Theme.bloodDeep, Theme.bloodDeep, Theme.blood, Theme.petrolDeep];
        Shards.band(ctx, 0, 0, height, depth, 46, true, false, Shards.dice(21), tones, Theme.redDeep, 0.12, Theme.joint);
        Shards.band(ctx, width, 0, height, -depth, 46, true, false, Shards.dice(21), tones, Theme.redDeep, 0.12, Theme.joint);
    }
}
