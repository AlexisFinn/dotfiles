// The tray menus are platform menus, which need a QApplication.
//@ pragma UseQApplication
// Icons follow the GTK icon theme; without it Qt finds no theme and icons are missing.
//@ pragma Env QT_QPA_PLATFORMTHEME=gtk3
//@ pragma DropExpensiveFonts
// Names the state directory of the shell, whatever the path it is started from.
//@ pragma ShellId desk
import QtQuick
import Quickshell
import qs.services.theme
import qs.surfaces

// The desktop shell. Each line is one part of it:
//   core/      what the machine and the session say, without any looks
//   services/  what the shell does, without any looks
//   surfaces/  its windows: where they stand, what they reserve, how they take input
//   widgets/   unstyled pieces shared by the themes
//   themes/    the looks, one directory per theme, each with the same set of files
ShellRoot {
    ThemeControl {}
    Bars {}
    LauncherSurface {}
    Session {}
}
