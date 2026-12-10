import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core
import qs.themes

// One bar per screen, along its top edge. The window only places the bar and reserves its
// room: what it shows is the bar of the chosen theme, whose implicit height sets its own.
Variants {
    model: Screens.all

    PanelWindow {
        id: window

        required property var modelData
        screen: modelData

        readonly property int thickness: content.item?.implicitHeight ?? 1

        anchors {
            top: !Screens.preview
            bottom: Screens.preview
            left: true
            right: true
        }
        implicitHeight: thickness
        exclusiveZone: Screens.preview ? 0 : thickness
        color: "transparent"
        WlrLayershell.namespace: "desk-bar"
        WlrLayershell.layer: Screens.preview ? WlrLayer.Overlay : WlrLayer.Top

        Loader {
            id: content
            anchors.fill: parent
            sourceComponent: Themes.part("bar")
        }
    }
}
