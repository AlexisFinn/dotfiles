import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets

// The icons of the system tray in a row, without any backdrop. A left click activates an
// application, any other click opens its menu under the icon.
Row {
    id: root

    // The window the menus open from.
    required property var window
    property int iconSize: 16

    readonly property int count: SystemTray.items.values.length

    Repeater {
        model: SystemTray.items

        IconImage {
            id: icon
            required property var modelData
            source: modelData.icon
            implicitSize: root.iconSize

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: event => {
                    if (event.button === Qt.LeftButton && !icon.modelData.onlyMenu) {
                        icon.modelData.activate();
                    } else if (icon.modelData.hasMenu) {
                        const at = icon.mapToItem(null, 0, icon.height + 6);
                        icon.modelData.display(root.window, at.x, at.y);
                    }
                }
            }
        }
    }
}
