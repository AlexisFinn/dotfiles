import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import "Rune.js" as Rune

// The launcher, over the focused screen: a standing stone under its glowing rune, with the
// matches carved in its face and the selected one on a vein of light.
//
// It lists the installed applications (`qs ipc … call launcher toggle`), or serves as a menu
// for a script (`… call launcher menu <request file>`): the request is a JSON file naming the
// rows and a FIFO, on which the answer is written as three lines: `ok` or `cancel`, the text,
// and the position of the chosen row in the request (-1 for typed text).
Scope {
    id: root

    property bool open: false
    property string query: ""
    property int selected: 0
    property var screen: null

    // When set, the launcher opens on that screen and leaves the keyboard alone.
    property string previewScreen: ""

    // What a menu request asked for; null while the launcher lists the applications.
    property var menu: null

    // How many times each application was launched from here, by desktop entry id.
    property var usage: ({})

    readonly property var rows: menu ? menuRows(menu) : applicationRows(DesktopEntries.applications.values, usage)
    readonly property var results: ranked(rows, query)
    readonly property bool hasList: !(menu?.promptOnly ?? false)

    readonly property int rowHeight: 44

    function folded(text) {
        return String(text ?? "").toLowerCase().normalize("NFD").replace(/[̀-ͯ]/g, "");
    }

    function applicationRows(entries, counts) {
        return entries.filter(entry => !entry.noDisplay).sort((a, b) => a.name.localeCompare(b.name)).map((entry, order) => ({
                    label: entry.name,
                    detail: entry.genericName || entry.comment,
                    more: folded([entry.genericName, entry.keywords, entry.id, entry.comment].join(" ")),
                    icon: entry.icon,
                    uses: counts[entry.id] ?? 0,
                    order,
                    entry
                }));
    }

    function menuRows(request) {
        return request.items.map((label, order) => ({
                    label,
                    detail: "",
                    more: "",
                    icon: "",
                    uses: 0,
                    order,
                    isActive: request.active.includes(order),
                    isUrgent: request.urgent.includes(order)
                }));
    }

    // How well a row answers the search: the start of its label first, then the start of one of
    // its words, the inside of its label, its description, and last its letters in order.
    function score(row, wanted) {
        const label = folded(row.label);
        if (label.startsWith(wanted))
            return 5;
        if (label.split(/[\s\-_.]+/).some(word => word.startsWith(wanted)))
            return 4;
        if (label.includes(wanted))
            return 3;
        if (row.more.includes(wanted))
            return 2;
        let matched = 0;
        for (const letter of label) {
            if (letter === wanted[matched])
                matched += 1;
        }
        return matched === wanted.length ? 1 : 0;
    }

    function ranked(candidates, text) {
        const wanted = folded(text).trim();
        const scored = candidates.map(row => ({
                    row,
                    score: wanted === "" ? 1 : score(row, wanted)
                })).filter(item => item.score > 0);
        scored.sort((a, b) => b.score - a.score || b.row.uses - a.row.uses || a.row.order - b.row.order);
        return scored.map(item => item.row);
    }

    function show(request) {
        answer("cancel", "");
        const focused = previewScreen !== "" ? previewScreen : Hyprland.focusedMonitor?.name;
        screen = Quickshell.screens.find(candidate => candidate.name === focused) ?? Quickshell.screens[0];
        menu = request;
        query = "";
        selected = 0;
        open = true;
    }

    function dismiss() {
        answer("cancel", "");
        open = false;
    }

    // Writes the answer of the menu request in progress, once.
    function answer(status, text, position = -1) {
        if (!menu)
            return;
        reply.exec(["sh", "-c", 'printf "%s\\n%s\\n%s\\n" "$1" "$2" "$3" > "$4"', "sh", status, text, String(position), menu.reply]);
        menu = null;
    }

    function accept() {
        const row = results[selected];
        if (!menu) {
            if (!row)
                return;
            const counts = Object.assign({}, usage);
            counts[row.entry.id] = (counts[row.entry.id] ?? 0) + 1;
            usage = counts;
            usageFile.setText(JSON.stringify(counts));
            open = false;
            row.entry.execute();
        } else if (hasList && row) {
            answer("ok", row.label, row.order);
            open = false;
        } else if (!menu.noCustom || !hasList) {
            answer("ok", query);
            open = false;
        }
    }

    function move(step) {
        if (results.length > 0)
            selected = (selected + step + results.length) % results.length;
    }

    IpcHandler {
        target: "launcher"

        function toggle(): void {
            if (root.open)
                root.dismiss();
            else
                root.show(null);
        }

        function close(): void {
            root.dismiss();
        }

        function menu(requestFile: string): void {
            request.path = "";
            request.path = requestFile;
        }
    }

    FileView {
        id: request
        blockLoading: true
        printErrors: false
        onLoaded: {
            let asked;
            try {
                asked = JSON.parse(text());
            } catch (e) {
                return;
            }
            if (typeof asked.reply !== "string")
                return;
            root.show({
                items: asked.items ?? [],
                active: asked.active ?? [],
                urgent: asked.urgent ?? [],
                prompt: asked.prompt ?? "",
                message: asked.message ?? "",
                placeholder: asked.placeholder ?? "",
                promptOnly: asked.promptOnly ?? false,
                noCustom: asked.noCustom ?? false,
                reply: asked.reply
            });
        }
    }

    Process {
        id: reply
    }

    FileView {
        id: usageFile
        path: Quickshell.statePath("launcher-usage.json")
        printErrors: false
        onLoaded: {
            try {
                root.usage = JSON.parse(text());
            } catch (e) {
                root.usage = {};
            }
        }
    }

    PanelWindow {
        visible: root.open
        screen: root.screen ?? Quickshell.screens[0]
        color: Qt.rgba(0, 0, 0, 0.35)
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.namespace: "runebar-launcher"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: root.previewScreen !== "" ? WlrKeyboardFocus.None : WlrKeyboardFocus.Exclusive

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        onVisibleChanged: {
            if (visible) {
                input.text = "";
                input.forceActiveFocus();
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.dismiss()
        }

        Item {
            id: glade
            width: 780
            height: root.hasList ? 704 : 334 + (message.visible ? message.height + 8 : 0)
            anchors.centerIn: parent
            scale: Math.min(1, (parent.width - 40) / width, (parent.height - 40) / height)

            // The standing stone: `side` in from each side of the glade, its shoulders rounding
            // off over the topmost `dome` of its height. Grass hides its foot, `turf` deep.
            readonly property int side: 92
            readonly property int stoneTop: 18
            readonly property int dome: 126
            readonly property int turf: 30
            readonly property int ground: height - 8
            readonly property real runeY: stoneTop + 60

            // Clicks on the glade do not reach the backdrop, which closes the launcher.
            MouseArea {
                anchors.fill: parent
            }

            Canvas {
                id: scene
                anchors.fill: parent

                onWidthChanged: requestPaint()
                onHeightChanged: requestPaint()

                Connections {
                    target: Theme
                    function onPaletteChanged() {
                        scene.requestPaint();
                    }
                }

                onPaint: {
                    const ctx = getContext("2d");
                    ctx.reset();
                    const stoneTones = Theme.stoneTones;
                    const mossTones = Theme.mossTones;
                    const runeTones = Theme.runeTones;
                    const ground = glade.ground;
                    const x = glade.side;
                    const y = glade.stoneTop;
                    const wide = width - 2 * glade.side;
                    const tall = ground - y;

                    // A lesser stone stands further off on the left, its rune awake too.
                    const far = [14, ground - 104, 56, 104, 36];
                    Rune.hewn(ctx, () => Rune.menhir(ctx, far[0], far[1], far[2], far[3], far[4]), stoneTones, 2);
                    Rune.moss(ctx, Rune.menhirCrown(far[0], far[1], far[2], far[3], far[4], 0.25, 2.3), 4.6, 12, mossTones, 7);
                    Rune.rune(ctx, far[0] + far[2] * 0.52, far[1] + 44, 11, 1, {
                        turns: 1.7,
                        start: 2.3,
                        width: 2,
                        groove: null,
                        tones: runeTones,
                        halo: 15
                    });

                    // The great stone, with the light of its rune washing over its crown.
                    const trace = () => Rune.menhir(ctx, x, y, wide, tall, glade.dome);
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
                    Rune.glow(ctx, width / 2, glade.runeY, 190, Theme.runeDeep, 0.34);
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

                    Rune.rune(ctx, width / 2, glade.runeY, 31, 1, {
                        turns: 1.85,
                        start: 2.3,
                        width: 5,
                        groove: null,
                        tones: runeTones,
                        halo: 44
                    });
                    // Sparks rise from the rune.
                    for (let index = 0; index < 6; index++) {
                        const turn = -0.4 - 2.3 * Rune.noise(index * 3.1 + 1);
                        const reach = 42 + 26 * Rune.noise(index * 1.7 + 4);
                        Rune.firefly(ctx, width / 2 + Math.cos(turn) * reach * 1.5, glade.runeY + Math.sin(turn) * reach * 0.62 + 6, 1.4 + 1.2 * Rune.noise(index), runeTones);
                    }

                    // The cottage stands in front of the stone, its lamps lit.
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

                    // The meadow: grass over the foot of the stones, flowers on the left, and
                    // fireflies in the dark on both sides.
                    const lie = px => ground + 7 - 3 * Math.sin(px / 61 + 1);
                    Rune.grass(ctx, 2, width - 2, lie, glade.turf, 2.6, 3, Theme.grassTones);
                    const blooms = [[30, 40, 5, 9, Theme.petal], [58, 30, -4, 8, Theme.petalPale], [80, 46, 3, 9, Theme.petal], [104, 27, 5, 7, Theme.petalPale], [width - 150, 26, -4, 7, Theme.petalPale], [width - 14, 22, -3, 7, Theme.petal]];
                    for (const [bx, rise, lean, size, color] of blooms)
                        Rune.flower(ctx, bx, lie(bx), rise, lean, size, mossTones.mid, color, Theme.lampCore);
                    Rune.grass(ctx, 2, width - 2, lie, glade.turf * 0.55, 3.4, 11, Theme.grassTones);
                    for (let index = 0; index < 11; index++) {
                        const left = index % 2 === 0;
                        const fx = (left ? 8 : width - glade.side + 14) + (glade.side - 22) * Rune.noise(index * 2.3 + 1);
                        const fy = 40 + (ground - 230) * Rune.noise(index * 4.1 + 3);
                        Rune.firefly(ctx, fx, fy, 1 + 1.6 * Rune.noise(index + 6), runeTones);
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
                text: root.menu ? root.menu.prompt : "Applications"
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
                        visible: root.hasList
                        text: root.results.length + " / " + root.rows.length
                        font.family: Theme.valueFont
                        font.pixelSize: 13
                        color: Theme.textDim
                        opacity: 0.7
                    }

                    TextInput {
                        id: input
                        x: 38
                        width: parent.width - 58 - (count.visible ? count.width + 12 : 0)
                        anchors.verticalCenter: parent.verticalCenter
                        clip: true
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

                        onTextChanged: {
                            root.query = text;
                            root.selected = 0;
                        }

                        Keys.onPressed: event => {
                            const control = event.modifiers & Qt.ControlModifier;
                            if (event.key === Qt.Key_Escape) {
                                root.dismiss();
                            } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                                root.accept();
                            } else if (event.key === Qt.Key_Down || event.key === Qt.Key_Tab || (control && event.key === Qt.Key_N)) {
                                root.move(1);
                            } else if (event.key === Qt.Key_Up || event.key === Qt.Key_Backtab || (control && event.key === Qt.Key_P)) {
                                root.move(-1);
                            } else {
                                return;
                            }
                            event.accepted = true;
                        }
                    }

                    Text {
                        x: input.x + 4
                        width: input.width - 4
                        anchors.verticalCenter: input.verticalCenter
                        visible: input.text === ""
                        elide: Text.ElideRight
                        text: root.menu ? root.menu.placeholder : "Que cherches-tu ?"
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
                    text: root.menu?.message ?? ""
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
                    height: Math.floor((hint.y - 8 - y) / root.rowHeight) * root.rowHeight
                    visible: root.hasList
                    clip: true
                    model: root.results
                    currentIndex: root.selected
                    highlightMoveDuration: 0
                    boundsBehavior: Flickable.StopAtBounds

                    delegate: Item {
                        id: row
                        required property var modelData
                        required property int index
                        readonly property bool isSelected: index === root.selected
                        readonly property bool isUrgent: modelData.isUrgent ?? false
                        readonly property bool isActive: modelData.isActive ?? false
                        readonly property bool hasIcon: modelData.icon !== ""
                        readonly property real labelX: hasIcon ? 74 : 38

                        width: list.width
                        height: root.rowHeight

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
                                root.selected = row.index;
                                root.accept();
                            }
                        }
                    }
                }

                Text {
                    id: hint
                    y: parent.height - height
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: (root.hasList ? "Entrée  choisir   ·   Tab  suivant" : "Entrée  valider") + "   ·   Échap  fermer"
                    font.family: Theme.labelFont
                    font.pixelSize: 11
                    font.letterSpacing: 0.5
                    color: Theme.textDim
                    opacity: 0.6
                }
            }
        }
    }
}
