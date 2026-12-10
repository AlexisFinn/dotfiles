import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core
import qs.services.polkit
import qs.themes

// The password dialog of the polkit agent: a dimmed backdrop over the focused screen, which
// takes the keyboard, with the dialog of the chosen theme in its middle. It exists only while
// a program asks for a privilege.
LazyLoader {
    active: Polkit.active

    PanelWindow {
        screen: Screens.focused
        color: Qt.rgba(0, 0, 0, 0.45)
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.namespace: "desk-polkit"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        Loader {
            anchors.centerIn: parent
            focus: true
            sourceComponent: Themes.part("polkit")
        }
    }
}
