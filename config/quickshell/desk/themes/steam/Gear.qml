import QtQuick

// A brass gear wheel with `teeth` teeth, `pitch` apart along its pitch circle, turned by `turn`
// degrees. With `spokes`, its web is cut into that many windows. Its light does not turn with
// it, and its shadow falls to the right and below.
Item {
    id: root

    property int teeth: 16
    property real pitch: 15.7
    property real turn: 0
    property int spokes: 0

    readonly property real pitchRadius: teeth * pitch / (2 * Math.PI)
    readonly property real rootRadius: pitchRadius - 0.4 * pitch
    readonly property real outerRadius: pitchRadius + 0.3 * pitch

    width: 2 * Math.ceil(outerRadius) + 4
    height: width

    Rectangle {
        x: parent.width / 2 - root.pitchRadius + 3
        y: parent.height / 2 - root.pitchRadius + 5
        width: 2 * root.pitchRadius
        height: width
        radius: width / 2
        color: "black"
        opacity: 0.45
    }

    Canvas {
        id: wheel
        anchors.fill: parent
        rotation: root.turn

        onWidthChanged: requestPaint()

        onPaint: {
            const ctx = getContext("2d");
            const step = 2 * Math.PI / root.teeth;
            const inner = root.rootRadius, outer = root.outerRadius;
            ctx.reset();
            ctx.translate(width / 2, height / 2);

            ctx.beginPath();
            for (let index = 0; index < root.teeth; index++) {
                const angle = index * step;
                const flank = (radius, offset) => ctx.lineTo(radius * Math.cos(angle + offset * step), radius * Math.sin(angle + offset * step));
                flank(inner, -0.27);
                flank(outer, -0.13);
                flank(outer, 0.13);
                flank(inner, 0.27);
            }
            ctx.closePath();
            const metal = ctx.createRadialGradient(0, 0, 0, 0, 0, outer);
            metal.addColorStop(0, Theme.brassLight);
            metal.addColorStop(0.55, Theme.brass);
            metal.addColorStop(0.82, Qt.lighter(Theme.brass, 1.18));
            metal.addColorStop(1, Theme.brassDark);
            ctx.fillStyle = metal;
            ctx.fill();
            ctx.lineJoin = "round";
            ctx.lineWidth = 1;
            ctx.strokeStyle = Qt.rgba(0.08, 0.05, 0.02, 0.9);
            ctx.stroke();

            // The windows between the spokes, cut through the web.
            if (root.spokes > 0) {
                const sector = 2 * Math.PI / root.spokes;
                const gap = 0.16;
                const window = () => {
                    for (let index = 0; index < root.spokes; index++) {
                        const from = index * sector + gap, to = (index + 1) * sector - gap;
                        ctx.beginPath();
                        ctx.arc(0, 0, 0.68 * inner, from, to, false);
                        ctx.arc(0, 0, 0.34 * inner, to - 0.12, from + 0.12, true);
                        ctx.closePath();
                        ctx.fill();
                        ctx.stroke();
                    }
                };
                ctx.globalCompositeOperation = "destination-out";
                ctx.fillStyle = "black";
                ctx.strokeStyle = "transparent";
                window();
                ctx.globalCompositeOperation = "source-over";
                ctx.fillStyle = "transparent";
                ctx.strokeStyle = Qt.rgba(0.08, 0.05, 0.02, 0.9);
                window();
            }

            const ring = (radius, width, color) => {
                ctx.beginPath();
                ctx.arc(0, 0, radius, 0, 2 * Math.PI);
                ctx.lineWidth = width;
                ctx.strokeStyle = color;
                ctx.stroke();
            };
            ring(0.8 * inner, 1.4, Qt.rgba(0.08, 0.05, 0.02, 0.7));
            ring(0.8 * inner - 1.6, 1, Qt.rgba(1, 0.95, 0.75, 0.3));

            const disc = (radius, from, to) => {
                const shade = ctx.createLinearGradient(0, -radius, 0, radius);
                shade.addColorStop(0, from);
                shade.addColorStop(1, to);
                ctx.beginPath();
                ctx.arc(0, 0, radius, 0, 2 * Math.PI);
                ctx.fillStyle = shade;
                ctx.fill();
                ring(radius, 1, Qt.rgba(0.08, 0.05, 0.02, 0.85));
            };
            disc(0.27 * inner, Theme.brassLight, Theme.bronze);
            disc(0.13 * inner, Theme.bronze, Theme.ironDark);
        }
    }

    // The light, which falls from above whatever way the wheel is turned.
    Rectangle {
        anchors.centerIn: parent
        width: 2 * root.rootRadius
        height: width
        radius: width / 2
        gradient: Gradient {
            GradientStop { position: 0; color: Qt.rgba(1, 0.95, 0.8, 0.2) }
            GradientStop { position: 0.5; color: Qt.rgba(0, 0, 0, 0) }
            GradientStop { position: 1; color: Qt.rgba(0, 0, 0, 0.32) }
        }
    }
}
