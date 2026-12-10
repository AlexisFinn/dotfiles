pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.core

// The state of the launcher, without its looks.
//
// It lists the installed applications (`qs ipc … call launcher toggle`), or serves as a menu.
// For a script (`… call launcher menu <request file>`), the request is a JSON file naming the
// rows and a FIFO, on which the answer is written as three lines: `ok` or `cancel`, the text,
// and the position of the chosen row in the request (-1 for typed text). For another part of
// the shell (`ask()`), the answer goes to a function. A request may carry `previews`, an array
// parallel to `items` of image paths; `preview` is the image of the selected row.
Singleton {
    id: root

    property bool open: false
    property string query: ""
    property int selected: 0
    property var screen: null

    // What a menu request asked for; null while the launcher lists the applications.
    property var menu: null

    // How many times each application was launched from here, by desktop entry id.
    property var usage: ({})

    // What can be chosen: filled when the launcher is shown, emptied when it closes.
    property var rows: []
    readonly property var results: ranked(rows, query)
    readonly property bool hasList: !(menu?.promptOnly ?? false)

    // The image of the selected row, or an empty string when it has none.
    readonly property string preview: results[selected]?.preview ?? ""

    // Emitted each time the launcher is shown or shown again for another request.
    signal shown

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
                    preview: (request.previews ?? [])[order] ?? "",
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

    function refresh() {
        rows = !open ? [] : menu ? menuRows(menu) : applicationRows(DesktopEntries.applications.values, usage);
    }

    // The rows stay while the launcher closes, so that it keeps its content as it goes away. The
    // launcher window empties them with `refresh()` once it is hidden.
    onOpenChanged: {
        if (open)
            refresh();
    }

    function show(request) {
        answer("cancel", "");
        screen = Screens.focused;
        menu = request;
        query = "";
        selected = 0;
        open = true;
        refresh();
        shown();
    }

    function dismiss() {
        answer("cancel", "");
        open = false;
    }

    // Shows a menu and hands its answer to `callback(status, text, position)`. `request` gives
    // the fields of a menu request it needs, `items` at least.
    function ask(request, callback) {
        show(Object.assign({
            items: [],
            active: [],
            urgent: [],
            previews: [],
            prompt: "",
            message: "",
            placeholder: "",
            promptOnly: false,
            noCustom: false
        }, request, {
            reply: callback
        }));
    }

    // Gives the answer of the menu request in progress, once.
    function answer(status, text, position = -1) {
        if (!menu)
            return;
        const to = menu.reply;
        menu = null;
        if (typeof to === "function")
            to(status, text, position);
        else
            reply.exec(["sh", "-c", 'printf "%s\\n%s\\n%s\\n" "$1" "$2" "$3" > "$4"', "sh", status, text, String(position), to]);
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

    // The applications are found one at a time: the rows are built once they are all there.
    Connections {
        target: DesktopEntries.applications
        enabled: root.open && !root.menu
        function onValuesChanged() {
            Qt.callLater(root.refresh);
        }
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
                previews: asked.previews ?? [],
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
}
