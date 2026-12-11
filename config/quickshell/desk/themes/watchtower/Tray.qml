import QtQuick
import qs.widgets

// The tray: application icons behind a dark pane.
Item {
    id: root

    required property var window

    visible: icons.count > 0
    implicitWidth: icons.implicitWidth + 14
    implicitHeight: 22

    Rectangle {
        anchors.fill: parent
        radius: 2
        color: Theme.night
        border.width: 1
        border.color: Theme.glass
    }

    TrayIcons {
        id: icons
        anchors.centerIn: parent
        window: root.window
        spacing: 7
        iconSize: 16
    }
}
