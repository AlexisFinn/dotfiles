// The tray menus are platform menus, which need a QApplication.
//@ pragma UseQApplication
import QtQuick
import Quickshell

ShellRoot {
    id: root

    // LOFIBAR_PREVIEW=<screen name> shows a single bar, laid over the bottom of that screen, and
    // opens the launcher there.
    readonly property string previewScreen: Quickshell.env("LOFIBAR_PREVIEW") ?? ""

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
