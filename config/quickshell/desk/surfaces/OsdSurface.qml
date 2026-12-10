import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core
import qs.services.osd
import qs.themes

// The on-screen display: low on the focused screen, drawn by the chosen theme. It lets the
// pointer through and exists only while it has something to show.
LazyLoader {
    active: Osd.shown

    PanelWindow {
        screen: Screens.focused

        anchors.bottom: true
        margins.bottom: screen.height / 7
        exclusiveZone: 0
        implicitWidth: Math.max(content.implicitWidth, 1)
        implicitHeight: Math.max(content.implicitHeight, 1)
        color: "transparent"
        mask: Region {}
        WlrLayershell.namespace: "desk-osd"
        WlrLayershell.layer: WlrLayer.Overlay

        Loader {
            id: content
            sourceComponent: Themes.part("osd")
        }
    }
}
