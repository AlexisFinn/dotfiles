pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.services.launcher

// The history of the clipboard, without any looks of its own: it is picked from in the
// launcher (`qs ipc … call clipboard pick`). Only text is kept, in memory alone: it is lost
// when the shell stops, and `… call clipboard clear` empties it.
Singleton {
    id: root

    // Whether the clipboard is watched.
    property bool watching: false

    // What was copied, newest first, without doubles.
    property var entries: []

    readonly property int length: 40
    // Longer texts are left out.
    readonly property int longest: 20000

    function add(text) {
        if (text.trim() === "" || text.length > longest)
            return;
        entries = [text, ...entries.filter(entry => entry !== text)].slice(0, length);
    }

    // A text as one line of a list.
    function preview(text): string {
        const lines = text.trim().split("\n");
        const first = lines[0].trim().slice(0, 110);
        return lines.length > 1 ? first + "  ⏎ " + lines.length + " lignes" : first;
    }

    function pick() {
        const shown = entries;
        Launcher.ask({
            items: shown.map(preview),
            prompt: "Presse-papiers",
            placeholder: "Que veux-tu recoller ?",
            noCustom: true
        }, (status, text, position) => {
            if (status === "ok" && shown[position] !== undefined)
                Quickshell.execDetached(["wl-copy", "--", shown[position]]);
        });
    }

    // wl-paste runs the command at each copy, with the copied text on its standard input.
    Process {
        running: root.watching
        command: ["wl-paste", "--type", "text", "--watch", "sh", "-c", 'cat; printf "\\036\\n"']
        stdout: SplitParser {
            splitMarker: "\x1e\n"
            onRead: text => root.add(text)
        }
    }

    IpcHandler {
        target: "clipboard"

        function pick(): void {
            root.pick();
        }

        function clear(): void {
            root.entries = [];
        }
    }
}
