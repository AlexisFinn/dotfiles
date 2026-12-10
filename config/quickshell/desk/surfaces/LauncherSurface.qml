import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core
import qs.services.launcher
import qs.themes

// The window of the launcher: a dimmed backdrop over the focused screen, which takes the
// keyboard and closes on a click outside. What stands in it is the launcher of the chosen theme,
// scaled down on a screen too small for it. A menu row with an image shows it in the preview of
// the theme, to the right of the launcher, or above it when the screen is too narrow to hold both
// side by side.
//
// The launcher stands in the middle of the screen, or, for a theme whose `launcherEntry` is
// "rise", against its bottom edge: it rises from below the screen on opening and sinks back on
// closing, while the backdrop fades. The window stays up until it has sunk.
//
// The window is built in idle time after startup and then kept, so that it opens at once.
LazyLoader {
    loading: true

    PanelWindow {
        id: window

        readonly property bool rises: Themes.current.launcherEntry === "rise"

        // How far the launcher has come out: 0 below the screen, 1 in place.
        property real shown: Launcher.open ? 1 : 0

        Behavior on shown {
            enabled: window.rises

            NumberAnimation {
                duration: Launcher.open ? 280 : 200
                easing.type: Launcher.open ? Easing.OutCubic : Easing.InCubic
            }
        }

        // Once the launcher is hidden, its rows go.
        onShownChanged: {
            if (shown === 0 && !Launcher.open)
                Launcher.refresh();
        }

        visible: Launcher.open || shown > 0
        screen: Launcher.screen ?? Screens.focused
        color: Qt.rgba(0, 0, 0, (content.item?.backdrop ?? 0.35) * shown)
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.namespace: "desk-launcher"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: Launcher.open && !Screens.preview ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        MouseArea {
            anchors.fill: parent
            enabled: Launcher.open
            onClicked: Launcher.dismiss()
        }

        // What the theme shows about the edges of the screen, behind the launcher.
        Loader {
            id: frame
            anchors.fill: parent
            sourceComponent: Themes.current.launcherFrame ?? null
        }

        Binding {
            target: frame.item
            property: "shown"
            value: window.shown
            when: frame.item !== null
        }

        // Clicks on the launcher itself do not reach the backdrop.
        MouseArea {
            anchors.fill: content
        }

        Loader {
            id: content

            // The part of the launcher below the screen while it rises or sinks.
            readonly property real sunk: (1 - window.shown) * height * scale

            x: (parent.width - width) / 2
            y: window.rises ? parent.height - height + sunk : (parent.height - height) / 2
            transformOrigin: window.rises ? Item.Bottom : Item.Center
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
            readonly property real launcherTop: window.rises ? content.y + content.height - launcherHeight : (parent.height - launcherHeight) / 2
            readonly property bool beside: parent.width - (parent.width + launcherWidth) / 2 - gap >= width + 20

            active: Launcher.preview !== ""
            sourceComponent: Themes.part("preview")
            x: beside ? (parent.width + launcherWidth) / 2 + gap : (parent.width - width) / 2
            y: !beside ? Math.max(20, launcherTop - gap - height) : window.rises ? launcherTop + launcherHeight - height : (parent.height - height) / 2
        }
    }
}
