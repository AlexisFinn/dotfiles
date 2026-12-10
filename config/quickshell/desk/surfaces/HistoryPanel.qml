import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.core
import qs.services.notifications
import qs.themes

// The history of notifications: a panel down the right side of the focused screen, drawn by
// the chosen theme. It closes on Escape or on a click outside, and exists only while open.
LazyLoader {
    active: Notifications.historyOpen

    PanelWindow {
        id: panel

        screen: Screens.focused

        anchors {
            top: true
            bottom: true
            right: true
        }
        margins {
            top: 10
            bottom: 14
            right: 14
        }
        exclusiveZone: 0
        implicitWidth: Math.max(content.implicitWidth, 1)
        color: "transparent"
        WlrLayershell.namespace: "desk-history"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: Screens.preview ? WlrKeyboardFocus.None : WlrKeyboardFocus.OnDemand

        HyprlandFocusGrab {
            windows: [panel]
            active: !Screens.preview
            onCleared: Notifications.historyOpen = false
        }

        Loader {
            id: content
            anchors.fill: parent
            focus: true
            sourceComponent: Themes.part("history")
            Keys.onEscapePressed: Notifications.historyOpen = false
        }
    }
}
