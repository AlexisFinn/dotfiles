import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core
import qs.services.launcher
import qs.themes

// The window of the launcher: a dimmed backdrop over the focused screen, which takes the
// keyboard and closes on a click outside. What stands in its middle is the launcher of the
// chosen theme, scaled down on a screen too small for it. A menu row with an image shows it in
// the preview of the theme, to the right of the launcher, or above it when the screen is too
// narrow to hold both side by side.
//
// The window is built in idle time after startup and then kept, so that it opens at once.
LazyLoader {
    loading: true

    PanelWindow {
        visible: Launcher.open
        screen: Launcher.screen ?? Screens.focused
        color: Qt.rgba(0, 0, 0, content.item?.backdrop ?? 0.35)
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.namespace: "desk-launcher"
        WlrLayershell.layer: WlrLayer.Overlay
        // height: screen?.height ?? 800
        WlrLayershell.keyboardFocus: Screens.preview ? WlrKeyboardFocus.None : WlrKeyboardFocus.Exclusive

        anchors {
            top: true 
            bottom: true
            left: true
            right: true
        }

        MouseArea {
            anchors.fill: parent
            onClicked: Launcher.dismiss()
        }

        // Clicks on the launcher itself do not reach the backdrop.
        MouseArea {
            anchors.fill: content
        }

        Loader {
            id: content
            anchors.centerIn: parent
            scale: Math.min(1, (parent.width - 40) / Math.max(width, 1), (parent.height - 40) / Math.max(height, 1))
            sourceComponent: Themes.part("launcher")
        }

        // Clicks on the preview do not reach the backdrop either.
        MouseArea {
            anchors.fill: preview
            enabled: preview.active
        }

        Loader {
            id: preview

            readonly property real gap: 24
            readonly property real launcherWidth: content.width * content.scale
            readonly property real launcherHeight: content.height * content.scale
            readonly property bool beside: parent.width - (parent.width + launcherWidth) / 2 - gap >= width + 20

            active: Launcher.preview !== ""
            sourceComponent: Themes.part("preview")
            x: beside ? (parent.width + launcherWidth) / 2 + gap : (parent.width - width) / 2
            y: beside ? (parent.height - height) / 2 : Math.max(20, (parent.height - launcherHeight) / 2 - gap - height)
        }
    }
}
