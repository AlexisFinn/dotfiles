import QtQuick
import Quickshell
import Quickshell.Io
import qs.themes

// Lets scripts read and change the theme: `qs ipc … call theme set <name>`.
Scope {
    IpcHandler {
        target: "theme"

        function get(): string {
            return Themes.name;
        }

        function list(): string {
            return Themes.names.join("\n");
        }

        // Answers whether a theme of that name exists.
        function set(name: string): bool {
            return Themes.choose(name);
        }
    }
}
