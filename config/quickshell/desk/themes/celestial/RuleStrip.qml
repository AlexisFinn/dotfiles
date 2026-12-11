import QtQuick
import "Sky.js" as Sky

// The graduated rule of the chart, drawn at `level` along each of `spans` ([from, to] pairs):
// a gold hairline with a mark every few pixels, a longer one every fifth, and a small star in
// the middle of each span.
Canvas {
    id: root

    property real level: height / 2
    property var spans: []

    onSpansChanged: requestPaint()
    onLevelChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        const marks = [];
        for (let index = 0; index < spans.length; index++) {
            const from = spans[index][0];
            const to = spans[index][1];
            if (to - from < 40)
                continue;
            const middle = Math.round((from + to) / 2);
            marks.push(from, level + 0.5, middle - 12, level + 0.5, middle + 12, level + 0.5, to, level + 0.5);
            for (let step = 1; middle - 12 - step * 8 > from; step++) {
                const depth = step % 5 === 0 ? 5 : 2.5;
                marks.push(middle - 12 - step * 8 + 0.5, level, middle - 12 - step * 8 + 0.5, level + depth);
                marks.push(middle + 12 + step * 8 - 0.5, level, middle + 12 + step * 8 - 0.5, level + depth);
            }
            Sky.starPath(ctx, middle, level + 0.5, 6, 0.3 * index);
            ctx.fillStyle = Theme.faded(Theme.gold, 0.85);
            ctx.fill();
        }
        Sky.strokeAll(ctx, marks, Theme.faded(Theme.gold, 0.5), 1);
    }
}
