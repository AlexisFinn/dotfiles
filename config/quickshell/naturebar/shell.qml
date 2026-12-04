// The tray menus are platform menus, which need a QApplication.
//@ pragma UseQApplication
// Icons follow the GTK icon theme, as in DMS; without it Qt finds no theme and icons are missing.
//@ pragma Env QT_QPA_PLATFORMTHEME=gtk3
import QtQuick
import Quickshell

ShellRoot {
    id: root

    // NATUREBAR_PREVIEW=<screen name> shows a single bar, laid over the bottom of that screen, and
    // opens the launcher there.
    readonly property string previewScreen: Quickshell.env("NATUREBAR_PREVIEW") ?? ""

    Launcher {
        previewScreen: root.previewScreen
    }

    Variants {
        model: Quickshell.screens.filter(s => root.previewScreen === "" || s.name === root.previewScreen)

        Bar {
            required property var modelData
            screen: modelData
            preview: root.previewScreen !== ""
        }
    }
}
