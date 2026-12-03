import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import "Torii.js" as Torii

// The launcher, over the focused screen: a shrine gate under the snow, with the matches listed
// between its posts and the selected one on a stroke of crimson ink.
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
        WlrLayershell.namespace: "toriibar-launcher"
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
            id: shrine
            width: 720
            height: root.hasList ? 696 : 318 + (message.visible ? message.height + 8 : 0)
            anchors.centerIn: parent
            scale: Math.min(1, (parent.width - 40) / width, (parent.height - 40) / height)

            // The gate: its lintel spans the whole width and its posts stand `inset` in from the
            // sides; the tie beam, `tie` below the top of the gate, closes the top of the pane.
            // Snow lies up to `drift` deep along the ground.
            readonly property int gateTop: 30
            readonly property int sag: 14
            readonly property int lintel: 22
            readonly property int inset: 58
            readonly property int post: 26
            readonly property int tie: 70
            readonly property int tieDepth: 16
            readonly property int drift: 27

            // Clicks on the gate do not reach the backdrop, which closes the launcher.
            MouseArea {
                anchors.fill: parent
            }

            Rectangle {
                id: pane
                x: shrine.inset + shrine.post - 5
                y: shrine.gateTop + shrine.tie + 4
                width: parent.width - 2 * x
                height: parent.height - y - 5
                color: Theme.pane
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
                    const tones = Theme.blossom;
                    const tieTop = shrine.gateTop + shrine.tie;
                    const tieOut = 28;

                    Torii.gate(ctx, 0, shrine.gateTop, width, height - shrine.gateTop - 3, {
                        sag: shrine.sag,
                        lintel: shrine.lintel,
                        slant: 12,
                        inset: shrine.inset,
                        post: shrine.post,
                        lean: 5,
                        tie: shrine.tie,
                        tieDepth: shrine.tieDepth,
                        tieOut,
                        timber: Theme.timber,
                        light: Theme.timberLight,
                        deep: Theme.timberDeep
                    });
                    Torii.snowOn(ctx, 2, width - 2, Torii.lintelEdge(0, width, shrine.gateTop, shrine.sag), 11, 2, Theme.snow, Theme.snowShade);
                    // Snow on the ends of the tie beam, which stick out of the posts.
                    Torii.snowOn(ctx, shrine.inset - tieOut, shrine.inset + 3, () => tieTop, 5, 5, Theme.snow, Theme.snowShade);
                    Torii.snowOn(ctx, width - shrine.inset - 3, width - shrine.inset + tieOut, () => tieTop, 5, 7.5, Theme.snow, Theme.snowShade);

                    // The ground, with the wanderer walking up to the gate in the pale light of the
                    // mist, and petals on the snow.
                    const ground = height - 1.5;
                    const lie = x => ground - Torii.drift(x, 3, width - 3, shrine.drift, 9);
                    const mist = ctx.createRadialGradient(27, ground - 30, 4, 27, ground - 30, 46);
                    mist.addColorStop(0, Theme.faded(Theme.ice, 0.62));
                    mist.addColorStop(1, Theme.faded(Theme.ice, 0));
                    ctx.beginPath();
                    ctx.arc(27, ground - 30, 46, 0, 2 * Math.PI);
                    ctx.fillStyle = mist;
                    ctx.fill();
                    Torii.wanderer(ctx, 9, lie(27) + 1, 1.8, Theme.timberDeep, Theme.snow);
                    Torii.snowOn(ctx, 3, width - 3, () => ground, shrine.drift, 9, Theme.snow, Theme.snowShade);
                    for (let index = 0; index < 9; index++) {
                        const x = width * (0.3 + 0.68 * Torii.noise(index * 2.3 + 4));
                        Torii.dab(ctx, x, lie(x) + 4 + 5 * Torii.noise(index + 9), 5.4, 2.6, Torii.noise(index) * 3, index % 3 ? tones.mid : tones.deep);
                    }

                    // A bough in blossom reaches in from the top right corner, over the end of
                    // the lintel, and hangs down the right of the gate, shedding petals. Snow
                    // lies along the top of its two limbs.
                    const right = width;
                    const along = [[right + 8, 2], [right - 34, 18], [right - 92, 10], [right - 150, 22], [right - 206, 12], [right - 250, 20]];
                    const down = [[right - 34, 18], [right - 14, 56], [right - 27, 104], [right - 10, 150], [right - 22, 196]];
                    const twigs = [[[right - 92, 10], [right - 112, 28], [right - 134, 34]], [[right - 150, 22], [right - 172, 6], [right - 196, -2]], [[right - 206, 12], [right - 226, 30]], [[right - 14, 56], [right - 44, 70], [right - 58, 88]], [[right - 27, 104], [right - 4, 116]], [[right - 10, 150], [right - 40, 160]]];
                    const snowed = (points, lift) => points.map(([x, y]) => [x - 0.5, y - lift]);
                    Torii.bough(ctx, along, 8, 3, Theme.timberLight, Theme.barkShade);
                    Torii.bough(ctx, snowed(along.slice(0, 5), 2.2), 3.4, 1.2, Theme.snow, Theme.faded(Theme.snow, 0));
                    Torii.bough(ctx, down, 5.5, 2.2, Theme.timberLight, Theme.barkShade);
                    Torii.bough(ctx, snowed(down, 0).map(([x, y]) => [x - 1.6, y - 0.6]), 2.2, 1, Theme.snow, Theme.faded(Theme.snow, 0));
                    for (const twig of twigs)
                        Torii.bough(ctx, twig, 1.8, 1.1, Theme.bark, Theme.barkShade);
                    const blooms = [[right - 250, 20, 14], [right - 226, 30, 9], [right - 196, 1, 11], [right - 172, 8, 8], [right - 134, 34, 12], [right - 112, 27, 7], [right - 64, 3, 11], [right - 20, 36, 9], [right - 58, 88, 13], [right - 44, 70, 8], [right - 5, 116, 10], [right - 40, 160, 11], [right - 22, 196, 14], [right - 8, 176, 8], [right - 232, 6, 7], [right - 30, 128, 7], [right - 76, 98, 6]];
                    blooms.forEach(([x, y, size], index) => Torii.cluster(ctx, x, y, size, index * 3.7 + 2, tones));
                    for (let index = 0; index < 12; index++) {
                        const x = right - 54 + 50 * Torii.noise(index * 1.9 + 1);
                        const y = 226 + (height - 290) * Torii.noise(index * 3.3 + 2);
                        Torii.dab(ctx, x, y, 6, 3, Torii.noise(index + 5) * 3, index % 3 ? tones.mid : tones.pale);
                    }
                }
            }

            // What is asked, on the tablet that hangs between the lintel and the tie beam.
            Rectangle {
                id: tablet
                anchors.horizontalCenter: parent.horizontalCenter
                y: shrine.gateTop + shrine.sag + shrine.lintel - 6
                width: Math.max(220, header.width + 60)
                height: shrine.tie - shrine.sag - shrine.lintel + 12
                radius: 3
                color: Theme.timberDeep
                border.width: 1
                border.color: Theme.faded(Theme.ice, 0.5)

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 4
                    radius: 2
                    color: "transparent"
                    border.width: 1
                    border.color: Theme.faded(Theme.crimson, 0.55)
                }

                Text {
                    id: header
                    anchors.centerIn: parent
                    width: Math.min(implicitWidth, 420)
                    elide: Text.ElideRight
                    text: root.menu ? root.menu.prompt : "Applications"
                    font.family: Theme.labelFont
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                    font.capitalization: Font.AllUppercase
                    font.letterSpacing: 3
                    color: Theme.snow
                }
            }

            Item {
                id: opening
                anchors.fill: pane
                anchors.leftMargin: 26
                anchors.rightMargin: 26
                anchors.topMargin: shrine.tieDepth + 12
                anchors.bottomMargin: shrine.drift - 2

                // The search field: a hollow edged with ice.
                Rectangle {
                    id: field
                    width: parent.width
                    height: 44
                    radius: 4
                    color: Theme.faded(Theme.ice, 0.06)
                    border.width: 1
                    border.color: Theme.faded(Theme.ice, input.text === "" ? 0.3 : 0.6)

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
                        x: 20
                        width: parent.width - 40 - (count.visible ? count.width + 12 : 0)
                        anchors.verticalCenter: parent.verticalCenter
                        clip: true
                        font.family: Theme.labelFont
                        font.pixelSize: 16
                        color: Theme.text
                        selectionColor: Theme.crimsonDeep
                        selectedTextColor: Theme.snow
                        cursorDelegate: Rectangle {
                            width: 2
                            radius: 1
                            color: Theme.crimson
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

                        // The selected row lies on a stroke of crimson ink.
                        Canvas {
                            anchors.fill: parent
                            visible: row.isSelected
                            opacity: 0.9
                            onVisibleChanged: requestPaint()
                            onPaint: {
                                const ctx = getContext("2d");
                                ctx.reset();
                                Torii.brush(ctx, 0, 6, width, height - 12, Theme.crimsonDeep, 3);
                            }
                        }

                        // Blossom marks the selected row; a menu marks its own rows, in red
                        // for the urgent ones and in green for the finished ones.
                        Blossom {
                            x: 10
                            anchors.verticalCenter: parent.verticalCenter
                            visible: row.isSelected || row.isUrgent || row.isActive
                            stage: row.isSelected ? 2 : 1
                            seed: 4
                            tones: row.isUrgent ? ({
                                        deep: Theme.alertDeep,
                                        mid: Theme.alert,
                                        pale: Qt.lighter(Theme.alert, 1.3)
                                    }) : row.isActive ? ({
                                        deep: Qt.darker(Theme.done, 1.7),
                                        mid: Theme.done,
                                        pale: Qt.lighter(Theme.done, 1.3)
                                    }) : ({
                                        deep: Theme.blush,
                                        mid: Theme.snow,
                                        pale: Theme.snow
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
                            color: row.isSelected ? Theme.snow : row.isUrgent ? Theme.alert : row.isActive ? Theme.done : Theme.faded(Theme.text, 0.85)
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
