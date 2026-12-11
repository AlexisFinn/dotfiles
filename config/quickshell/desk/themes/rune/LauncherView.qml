import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.services.launcher
import qs.widgets
import "Rune.js" as Rune

// The launcher: a standing stone that heaves out of the meadow at the bottom of the screen, with
// the matches carved in its face and the selected one on a vein of light. Its rune wakes as it
// settles. The meadow at its foot and the cottage in front of it stay where they are.
Item {
    id: glade
    width: 780
    height: Launcher.hasList ? 704 : 334 + (message.visible ? message.height + 8 : 0)

    // How dark the screen goes behind the launcher.
    readonly property real backdrop: 0.35
    readonly property int rowHeight: 44

    // How long the stone takes to come out of the ground, and to go back into it.
    readonly property int openDuration: 340
    readonly property int closeDuration: 220

    // How far the stone has come out of the ground: 0 buried, 1 standing.
    property real shown: 1

    // How bright the rune is: it wakes over the last of the way up.
    readonly property real lit: Math.max(0, Math.min(1, (shown - 0.7) / 0.3))

    // The standing stone: `side` in from each side of the glade, its shoulders rounding
    // off over the topmost `dome` of its height. Grass hides its foot, `turf` deep.
    readonly property int side: 92
    readonly property int stoneTop: 18
    readonly property int dome: 126
    readonly property int turf: 30
    readonly property int ground: height - 8
    readonly property real runeY: stoneTop + 60

    // Traces the outline of the great stone.
    function outline(ctx) {
        Rune.menhir(ctx, side, stoneTop, width - 2 * side, ground - stoneTop, dome);
    }

    Connections {
        target: Theme
        function onPaletteChanged() {
            rock.requestPaint();
            light.requestPaint();
            meadow.requestPaint();
        }
    }

    Item {
        id: stele

        // The stone shudders on its way.
        x: 2.4 * Math.sin(glade.shown * 46) * (1 - glade.shown)
        y: (1 - glade.shown) * glade.height
        width: parent.width
        height: parent.height

        Canvas {
            id: rock
            anchors.fill: parent

            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()

            onPaint: {
                const ctx = getContext("2d");
                ctx.reset();
                const stoneTones = Theme.stoneTones;
                const mossTones = Theme.mossTones;
                const ground = glade.ground;
                const x = glade.side;
                const y = glade.stoneTop;
                const wide = width - 2 * glade.side;
                const tall = ground - y;

                // A lesser stone stands further off on the left, its rune awake too.
                Rune.waystone(ctx, 14, ground - 104, 56, 104, 12, {
                    stone: stoneTones,
                    moss: mossTones,
                    rune: Theme.runeTones
                });

                const trace = () => glade.outline(ctx);
                ctx.globalAlpha = 0.4;
                ctx.save();
                ctx.translate(5, 4);
                trace();
                ctx.fillStyle = "black";
                ctx.fill();
                ctx.restore();
                ctx.globalAlpha = 0.97;
                Rune.hewn(ctx, trace, {
                    base: stoneTones.base,
                    light: Theme.moonlit,
                    deep: stoneTones.deep
                }, 3.6);
                ctx.globalAlpha = 1;
                ctx.save();
                trace();
                ctx.clip();
                // The planes of the rock: one that faces the moon, one turned away from it.
                const plane = (points, color) => {
                    ctx.beginPath();
                    ctx.moveTo(x + wide * points[0][0], y + tall * points[0][1]);
                    for (const point of points.slice(1))
                        ctx.lineTo(x + wide * point[0], y + tall * point[1]);
                    ctx.closePath();
                    ctx.fillStyle = color;
                    ctx.fill();
                };
                plane([[-0.02, 0.1], [0.3, -0.02], [0.17, 0.2], [0.075, 0.62], [0.085, 1.02], [-0.02, 1.02]], Theme.faded(Theme.moonlit, 0.09));
                plane([[0.3, -0.02], [0.8, -0.02], [0.9, 0.2], [0.17, 0.2]], Theme.faded(Theme.moonlit, 0.045));
                plane([[1.02, 0.05], [0.8, -0.02], [0.9, 0.2], [0.925, 0.5], [0.91, 1.02], [1.02, 1.02]], Theme.faded(stoneTones.deep, 0.5));
                for (let index = 0; index < 70; index++) {
                    const sx = x + wide * Rune.noise(index * 1.3 + 2);
                    const sy = y + tall * Rune.noise(index * 2.9 + 5);
                    Rune.dab(ctx, sx, sy, 2 + 3 * Rune.noise(index), 1.2 + 1.4 * Rune.noise(index + 3), Rune.noise(index + 7) * 3, Theme.faded(index % 3 ? stoneTones.deep : stoneTones.light, 0.2));
                }
                Rune.crack(ctx, [[x + wide * 0.2, y + 22], [x + wide * 0.215, y + 52], [x + wide * 0.19, y + 78], [x + wide * 0.2, y + 104]], stoneTones);
                Rune.crack(ctx, [[x + wide * 0.19, y + 78], [x + wide * 0.165, y + 92]], stoneTones);
                Rune.crack(ctx, [[x + wide * 0.84, y + 30], [x + wide * 0.815, y + 58], [x + wide * 0.835, y + 82], [x + wide * 0.81, y + 112]], stoneTones);
                Rune.crack(ctx, [[x + wide, tall * 0.55], [x + wide - 16, tall * 0.57], [x + wide - 22, tall * 0.61]], stoneTones);
                Rune.crack(ctx, [[x, tall * 0.78], [x + 15, tall * 0.8], [x + 19, tall * 0.84]], stoneTones);
                ctx.restore();

                Rune.moss(ctx, Rune.menhirCrown(x, y, wide, tall, glade.dome, 0.1, 1.3), 11, 2, mossTones, 24);
                Rune.moss(ctx, Rune.menhirCrown(x, y, wide, tall, glade.dome, 2.2, 2.9), 8, 9, mossTones, 14);
            }
        }

        // The great rune, the light it washes over the crown of the stone and its sparks.
        Canvas {
            id: light
            width: parent.width
            height: glade.runeY + 196
            opacity: glade.lit

            onWidthChanged: requestPaint()

            onPaint: {
                const ctx = getContext("2d");
                ctx.reset();
                const runeTones = Theme.runeTones;
                ctx.save();
                glade.outline(ctx);
                ctx.clip();
                Rune.glow(ctx, width / 2, glade.runeY, 190, Theme.runeDeep, 0.34);
                ctx.restore();
                Rune.rune(ctx, width / 2, glade.runeY, 31, 1, {
                    turns: 1.85,
                    start: 2.3,
                    width: 5,
                    groove: null,
                    tones: runeTones,
                    halo: 44
                });
                for (let index = 0; index < 6; index++) {
                    const turn = -0.4 - 2.3 * Rune.noise(index * 3.1 + 1);
                    const reach = 42 + 26 * Rune.noise(index * 1.7 + 4);
                    Rune.firefly(ctx, width / 2 + Math.cos(turn) * reach * 1.5, glade.runeY + Math.sin(turn) * reach * 0.62 + 6, 1.4 + 1.2 * Rune.noise(index), runeTones);
                }
            }
        }

        // What is asked, carved under the rune.
        Text {
            id: header
            anchors.horizontalCenter: parent.horizontalCenter
            y: glade.stoneTop + 101
            width: Math.min(implicitWidth, 420)
            elide: Text.ElideRight
            text: Launcher.menu ? Launcher.menu.prompt : "Applications"
            font.family: Theme.labelFont
            font.pixelSize: 13
            font.weight: Font.DemiBold
            font.capitalization: Font.AllUppercase
            font.letterSpacing: 4
            color: Theme.runeCore
            opacity: 0.9
        }

        Item {
            id: opening
            x: glade.side + 46
            y: glade.stoneTop + glade.dome + 6
            width: parent.width - 2 * x
            height: glade.ground - glade.turf + 4 - y

            // The search field: a hollow cut in the stone, its rim aglow once something
            // is typed.
            Rectangle {
                id: field
                width: parent.width
                height: 44
                radius: 7
                color: Theme.faded(Theme.stoneDeep, 0.78)
                border.width: 1
                border.color: Theme.faded(Theme.rune, input.text === "" ? 0.28 : 0.75)

                Rectangle {
                    x: 6
                    y: parent.height
                    width: parent.width - 12
                    height: 1
                    color: Theme.faded(Theme.stoneLight, 0.4)
                }

                Glyph {
                    x: 12
                    anchors.verticalCenter: parent.verticalCenter
                    carved: false
                    lit: 1
                    opacity: input.text === "" ? 0.6 : 1
                }

                Text {
                    id: count
                    anchors.right: parent.right
                    anchors.rightMargin: 18
                    anchors.verticalCenter: parent.verticalCenter
                    visible: Launcher.hasList
                    text: Launcher.results.length + " / " + Launcher.rows.length
                    font.family: Theme.valueFont
                    font.pixelSize: 13
                    color: Theme.textDim
                    opacity: 0.7
                }

                SearchInput {
                    id: input
                    x: 38
                    width: parent.width - 58 - (count.visible ? count.width + 12 : 0)
                    anchors.verticalCenter: parent.verticalCenter
                    font.family: Theme.labelFont
                    font.pixelSize: 16
                    color: Theme.text
                    selectionColor: Theme.runeDeep
                    selectedTextColor: "white"
                    cursorDelegate: Rectangle {
                        width: 2
                        radius: 1
                        color: Theme.rune
                    }
                }

                Text {
                    x: input.x + 4
                    width: input.width - 4
                    anchors.verticalCenter: input.verticalCenter
                    visible: input.text === ""
                    elide: Text.ElideRight
                    text: Launcher.menu ? Launcher.menu.placeholder : "Que cherches-tu ?"
                    font.family: input.font.family
                    font.pixelSize: input.font.pixelSize
                    font.italic: true
                    color: Theme.textDim
                    opacity: 0.55
                }
            }

            Text {
                id: message
                y: field.y + field.height + 10
                width: parent.width
                visible: text !== ""
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                text: Launcher.menu?.message ?? ""
                font.family: Theme.valueFont
                font.pixelSize: 14
                font.italic: true
                color: Theme.textDim
            }

            ListView {
                id: list
                y: (message.visible ? message.y + message.height : field.y + field.height) + 10
                width: parent.width
                // As tall as a whole number of rows.
                height: Math.floor((hint.y - 8 - y) / glade.rowHeight) * glade.rowHeight
                visible: Launcher.hasList
                clip: true
                model: Launcher.results
                currentIndex: Launcher.selected
                highlightMoveDuration: 0
                boundsBehavior: Flickable.StopAtBounds

                delegate: Item {
                    id: row
                    required property var modelData
                    required property int index
                    readonly property bool isSelected: index === Launcher.selected
                    readonly property bool isUrgent: modelData.isUrgent ?? false
                    readonly property bool isActive: modelData.isActive ?? false
                    readonly property bool hasIcon: modelData.icon !== ""
                    readonly property real labelX: hasIcon ? 74 : 38

                    width: list.width
                    height: glade.rowHeight

                    // The selected row lies on a vein of light that dies out towards the
                    // right, between two bright hairlines.
                    Rectangle {
                        anchors.fill: parent
                        anchors.topMargin: 4
                        anchors.bottomMargin: 4
                        visible: row.isSelected
                        radius: 6
                        gradient: Gradient {
                            orientation: Gradient.Horizontal
                            GradientStop { position: 0; color: Theme.faded(Theme.rune, 0.42) }
                            GradientStop { position: 0.55; color: Theme.faded(Theme.runeDeep, 0.3) }
                            GradientStop { position: 1; color: Theme.faded(Theme.runeDeep, 0.04) }
                        }

                        Repeater {
                            model: 2

                            Rectangle {
                                required property int index
                                x: 6
                                y: index === 0 ? 0 : parent.height - 1
                                width: parent.width - 12
                                height: 1
                                gradient: Gradient {
                                    orientation: Gradient.Horizontal
                                    GradientStop { position: 0; color: Theme.faded(Theme.runeCore, 0.85) }
                                    GradientStop { position: 0.7; color: Theme.faded(Theme.rune, 0.25) }
                                    GradientStop { position: 1; color: Theme.faded(Theme.rune, 0) }
                                }
                            }
                        }
                    }

                    // A lit rune marks the selected row; a menu marks its own rows, in red
                    // for the urgent ones and in green for the finished ones.
                    Glyph {
                        x: 10
                        anchors.verticalCenter: parent.verticalCenter
                        visible: row.isSelected || row.isUrgent || row.isActive
                        carved: false
                        lit: 1
                        halo: row.isSelected ? 4 : 0
                        tones: row.isUrgent ? Theme.alertTones : row.isActive ? Theme.doneTones : ({
                                    deep: Theme.rune,
                                    mid: Theme.runeCore,
                                    core: "white"
                                })
                    }

                    IconImage {
                        x: 38
                        anchors.verticalCenter: parent.verticalCenter
                        visible: row.hasIcon
                        implicitSize: 26
                        source: visible ? Quickshell.iconPath(row.modelData.icon, "application-x-executable") : ""
                    }

                    Text {
                        id: name
                        x: row.labelX
                        anchors.verticalCenter: parent.verticalCenter
                        width: Math.min(implicitWidth, (parent.width - row.labelX - 22) * (row.modelData.detail === "" ? 1 : 0.6))
                        elide: Text.ElideRight
                        text: row.modelData.label
                        font.family: Theme.labelFont
                        font.pixelSize: 15
                        font.weight: row.isSelected ? Font.Bold : Font.Normal
                        color: row.isSelected ? "white" : row.isUrgent ? Theme.alert : row.isActive ? Theme.done : Theme.faded(Theme.text, 0.85)
                    }

                    Text {
                        anchors.left: name.right
                        anchors.leftMargin: 14
                        anchors.right: parent.right
                        anchors.rightMargin: 22
                        anchors.verticalCenter: parent.verticalCenter
                        horizontalAlignment: Text.AlignRight
                        elide: Text.ElideRight
                        text: row.modelData.detail
                        font.family: Theme.valueFont
                        font.pixelSize: 14
                        font.italic: true
                        color: Theme.textDim
                        opacity: row.isSelected ? 1 : 0.65
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            Launcher.selected = row.index;
                            Launcher.accept();
                        }
                    }
                }
            }

            Text {
                id: hint
                y: parent.height - height
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: (Launcher.hasList ? "Entrée  choisir   ·   Tab  suivant" : "Entrée  valider") + "   ·   Échap  fermer"
                font.family: Theme.labelFont
                font.pixelSize: 11
                font.letterSpacing: 0.5
                color: Theme.textDim
                opacity: 0.6
            }
        }
    }

    // Clods fly from both sides of the stone while it breaks the ground, and are down again
    // before it stands.
    Repeater {
        model: 14

        Rectangle {
            required property int index
            readonly property real seed: index * 3.7 + 1
            readonly property int way: index % 2 ? 1 : -1
            readonly property real flight: Math.min(1, glade.shown * 1.3)
            readonly property real size: 5 + 8 * Rune.noise(seed)

            visible: glade.shown > 0 && flight < 1
            width: size
            height: size * 0.8
            radius: size * 0.3
            rotation: way * flight * 260
            color: index % 3 === 0 ? Theme.moss : Theme.earthLight
            opacity: Math.min(1, 3 * (1 - flight))
            x: glade.width / 2 + way * ((glade.width / 2 - glade.side) * (0.55 + 0.5 * Rune.noise(seed + 1)) + (40 + 90 * Rune.noise(seed + 2)) * flight)
            y: glade.ground - 6 - (160 + 300 * Rune.noise(seed + 3)) * flight * (1 - flight)
        }
    }

    // What stays in front of the stone: the earth it broke through, the cottage with its lamps
    // lit, and the meadow.
    Canvas {
        id: meadow
        y: parent.height - height
        width: parent.width
        height: 200
        opacity: Math.min(1, glade.shown * 3)

        onWidthChanged: requestPaint()

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            const ground = height - (glade.height - glade.ground);
            const mossTones = Theme.mossTones;

            for (let index = 0; index < 30; index++) {
                const cx = glade.side - 22 + (width - 2 * glade.side + 44) * (index + Rune.noise(index * 1.9)) / 30;
                const size = 15 + 17 * Rune.noise(index * 2.3 + 1);
                Rune.dab(ctx, cx, ground + 1 - 7 * Rune.noise(index * 3.1 + 2), size, size * 0.5, (Rune.noise(index + 4) - 0.5) * 0.5, index % 4 === 0 ? Theme.earthLight : Theme.earth);
            }

            Rune.cottage(ctx, width - 138, ground - 12, 134, {
                wall: Theme.wood,
                wallDeep: Theme.woodDeep,
                post: Theme.stoneLight,
                lamp: Theme.lamp,
                lampCore: Theme.lampCore,
                roof: {
                    tile: Theme.tile,
                    tileDeep: Theme.tileDeep,
                    edge: Theme.board,
                    gold: Theme.gold
                }
            });

            const lie = px => ground + 7 - 3 * Math.sin(px / 61 + 1);
            Rune.grass(ctx, 2, width - 2, lie, glade.turf, 2.6, 3, Theme.grassTones);
            const blooms = [[30, 40, 5, 9, Theme.petal], [58, 30, -4, 8, Theme.petalPale], [80, 46, 3, 9, Theme.petal], [104, 27, 5, 7, Theme.petalPale], [width - 150, 26, -4, 7, Theme.petalPale], [width - 14, 22, -3, 7, Theme.petal]];
            for (const [bx, rise, lean, size, color] of blooms)
                Rune.flower(ctx, bx, lie(bx), rise, lean, size, mossTones.mid, color, Theme.lampCore);
            Rune.grass(ctx, 2, width - 2, lie, glade.turf * 0.55, 3.4, 11, Theme.grassTones);
        }
    }
}
