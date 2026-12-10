import QtQuick

// A station bell seen from the side: crown, flared body and clapper. It is cast in metal that
// goes from `dark` to `light` and back, or cut out flat when both are the same.
Canvas {
    id: root

    property color light: Theme.brassLight
    property color dark: Theme.brassDark
    property color outline: Theme.ironDark
    property bool clapper: true

    implicitWidth: 20
    implicitHeight: 20

    readonly property string look: [light, dark, outline, clapper, width, height].join()
    onLookChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d");
        const side = Math.min(width, height);
        ctx.reset();
        ctx.translate((width - side) / 2, (height - side) / 2);
        ctx.scale(side, side);
        const metal = ctx.createLinearGradient(0.1, 0, 0.9, 0);
        metal.addColorStop(0, root.dark);
        metal.addColorStop(0.35, root.light);
        metal.addColorStop(1, root.dark);
        ctx.fillStyle = metal;
        ctx.strokeStyle = root.outline;
        ctx.lineWidth = 1 / side;
        ctx.lineJoin = "round";
        const cast = () => {
            ctx.fill();
            ctx.stroke();
        };
        ctx.beginPath();
        ctx.arc(0.5, 0.12, 0.07, 0, 2 * Math.PI);
        cast();
        if (root.clapper) {
            ctx.beginPath();
            ctx.arc(0.5, 0.86, 0.08, 0, 2 * Math.PI);
            cast();
        }
        ctx.beginPath();
        ctx.moveTo(0.5, 0.17);
        ctx.bezierCurveTo(0.76, 0.17, 0.72, 0.5, 0.78, 0.64);
        ctx.quadraticCurveTo(0.82, 0.74, 0.93, 0.78);
        ctx.lineTo(0.07, 0.78);
        ctx.quadraticCurveTo(0.18, 0.74, 0.22, 0.64);
        ctx.bezierCurveTo(0.28, 0.5, 0.24, 0.17, 0.5, 0.17);
        ctx.closePath();
        cast();
    }
}
