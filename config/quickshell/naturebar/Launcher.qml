import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import "Vine.js" as Vine

// The launcher, over the focused screen: a dark pane wreathed by the vine, in bloom at two
// corners, with the matches listed inside and the selected one on a band of sage.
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
        WlrLayershell.namespace: "naturebar-launcher"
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
            id: bower
            width: 640
            height: root.hasList ? 600 : 210 + (message.visible ? message.height + 8 : 0)
            anchors.centerIn: parent
            scale: Math.min(1, (parent.width - 40) / width, (parent.height - 40) / height)

            // How far the pane sits inside the bower, leaving room for the vine around it.
            readonly property int margin: 22
            readonly property int radius: 24

            // Clicks on the bower do not reach the backdrop, which closes the launcher.
            MouseArea {
                anchors.fill: parent
            }

            Rectangle {
                x: bower.margin + 4
                y: bower.margin + 8
                width: pane.width
                height: pane.height
                radius: bower.radius
                color: "black"
                opacity: 0.4
            }

            Rectangle {
                id: pane
                anchors.fill: parent
                anchors.margins: bower.margin
                radius: bower.radius
                color: Theme.faded(Theme.background, 0.94)
                border.width: 1
                border.color: Theme.faded(Theme.ink, 0.9)
            }

            // The vine twined round the pane, in bloom at two opposite corners, and a few petals
            // carried off by the wind.
            Canvas {
                id: garland
                anchors.fill: parent

                onWidthChanged: requestPaint()
                onHeightChanged: requestPaint()

                Connections {
                    target: Theme
                    function onPaletteChanged() {
                        garland.requestPaint();
                    }
                }

                onPaint: {
                    const ctx = getContext("2d");
                    const m = bower.margin - 5;
                    const path = Vine.roundedRectPath(m, m, width - 2 * m, height - 2 * m, bower.radius + 5);
                    ctx.reset();
                    Vine.vine(ctx, path, {
                        wave: Vine.fittedWave(path.length, 46),
                        amplitude: 3.2,
                        leafLength: 15,
                        leafWidth: 2.3,
                        weight: 1.15,
                        pale: Theme.stem,
                        mid: Theme.stemDeep,
                        light: Theme.leaf,
                        dark: Theme.leafDeep,
                        deep: Theme.leafShade
                    });

                    const flower = (x, y, r, turn) => Vine.blossom(ctx, x, y, r, Theme.petal, Theme.petalDeep, Theme.heart, turn);
                    const sprig = (x, y, angle, length) => Vine.leaf(ctx, x, y, angle, length, 2.6, 0.9, Theme.leaf, Theme.leafDeep, Theme.stem);
                    const cluster = (x, y, flip) => {
                        sprig(x, y, flip ? 0.5 : Math.PI + 0.5, 20);
                        sprig(x, y, flip ? -1.9 : Math.PI - 1.9, 17);
                        flower(x + flip * 15, y + flip * 3, 9, 0.5);
                        flower(x - flip * 3, y + flip * 15, 7, 1.3);
                        flower(x, y, 12, 0.2);
                        Vine.bud(ctx, x + flip * 27, y - flip * 3, 2, Theme.petalDeep);
                        Vine.bud(ctx, x - flip * 5, y + flip * 27, 1.7, Theme.petalDeep);
                    };
                    cluster(m + 9, m + 9, 1);
                    cluster(width - m - 9, height - m - 9, -1);

                    for (const [fx, fy, turn] of [[0.2, 0.5, 0.4], [0.5, 0.32, 2.1], [0.71, 0.85, 1.2], [0.88, 0.18, 2.8]]) {
                        ctx.save();
                        ctx.translate(bower.margin + fx * pane.width, m - 6 + fy * 12);
                        ctx.rotate(turn);
                        ctx.beginPath();
                        ctx.ellipse(-3, -1.6, 6, 3.2);
                        ctx.fillStyle = Theme.faded(Theme.petal, 0.85);
                        ctx.fill();
                        ctx.restore();
                    }
                }
            }

            Item {
                id: opening
                anchors.fill: pane
                anchors.margins: 26
                anchors.topMargin: 24
                anchors.bottomMargin: 18

                // What is asked, between two leaves.
                Row {
                    id: header
                    anchors.horizontalCenter: parent.horizontalCenter
                    height: 24
                    spacing: 10

                    Sprout {
                        anchors.verticalCenter: parent.verticalCenter
                        stage: 1
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.menu ? root.menu.prompt : "Applications"
                        font.family: Theme.labelFont
                        font.pixelSize: 15
                        font.weight: Font.DemiBold
                        font.letterSpacing: 2.5
                        color: Theme.petal
                    }

                    Sprout {
                        anchors.verticalCenter: parent.verticalCenter
                        stage: 1
                    }
                }

                // The search field: a shaded hollow edged with sage.
                Rectangle {
                    id: field
                    y: header.height + 12
                    width: parent.width
                    height: 44
                    radius: height / 2
                    color: Qt.rgba(0, 0, 0, 0.28)
                    border.width: 1
                    border.color: Theme.faded(Theme.leaf, input.text === "" ? 0.35 : 0.65)

                    Text {
                        id: count
                        anchors.right: parent.right
                        anchors.rightMargin: 20
                        anchors.verticalCenter: parent.verticalCenter
                        visible: root.hasList
                        text: root.results.length + " / " + root.rows.length
                        font.family: Theme.valueFont
                        font.pixelSize: 12
                        color: Theme.textDim
                        opacity: 0.7
                    }

                    TextInput {
                        id: input
                        x: 22
                        width: parent.width - 44 - (count.visible ? count.width + 12 : 0)
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.verticalCenterOffset: 1
                        clip: true
                        font.family: Theme.labelFont
                        font.pixelSize: 16
                        color: Theme.text
                        selectionColor: Theme.leafDeep
                        selectedTextColor: Theme.text
                        cursorDelegate: Rectangle {
                            width: 2
                            radius: 1
                            color: Theme.petal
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
                        x: input.x + 6
                        width: input.width - 6
                        anchors.verticalCenter: input.verticalCenter
                        visible: input.text === ""
                        elide: Text.ElideRight
                        text: root.menu ? root.menu.placeholder : "Que cherches-tu ?"
                        font: input.font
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
                    font.pixelSize: 13
                    font.italic: true
                    color: Theme.textDim
                }

                ListView {
                    id: list
                    y: (message.visible ? message.y + message.height : field.y + field.height) + 10
                    width: parent.width
                    height: hint.y - 8 - y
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
                        readonly property real labelX: hasIcon ? 78 : 42

                        width: list.width
                        height: root.rowHeight

                        // The selected row lies on a sage leaf-green band.
                        Rectangle {
                            anchors.fill: parent
                            anchors.topMargin: 3
                            anchors.bottomMargin: 3
                            radius: height / 2
                            visible: row.isSelected
                            color: Theme.faded(Theme.leaf, 0.2)
                            border.width: 1
                            border.color: Theme.faded(Theme.leaf, 0.6)
                        }

                        // A blossom marks the selected row; a menu marks its own rows, a red
                        // flower for the urgent ones and green leaves for the finished ones.
                        Sprout {
                            x: 14
                            anchors.verticalCenter: parent.verticalCenter
                            visible: row.isSelected || row.isUrgent || row.isActive
                            stage: row.isUrgent || !row.isActive ? 2 : 1
                            tint: row.isUrgent ? Theme.alert : Theme.petal
                            tintDeep: row.isUrgent ? Theme.alertDeep : Theme.petalDeep
                        }

                        IconImage {
                            x: 42
                            anchors.verticalCenter: parent.verticalCenter
                            visible: row.hasIcon
                            implicitSize: 26
                            source: visible ? Quickshell.iconPath(row.modelData.icon, "application-x-executable") : ""
                        }

                        Text {
                            id: name
                            x: row.labelX
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.verticalCenterOffset: 1
                            width: Math.min(implicitWidth, (parent.width - row.labelX - 22) * (row.modelData.detail === "" ? 1 : 0.6))
                            elide: Text.ElideRight
                            text: row.modelData.label
                            font.family: Theme.labelFont
                            font.pixelSize: 15
                            font.weight: row.isSelected ? Font.Bold : Font.Medium
                            color: row.isUrgent ? Theme.alert : row.isSelected ? Theme.text : row.isActive ? Theme.done : Theme.faded(Theme.text, 0.82)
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
                            font.pixelSize: 13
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
