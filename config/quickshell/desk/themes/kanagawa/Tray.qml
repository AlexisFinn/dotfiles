import QtQuick
import qs.widgets

// The tray: application icons after an ink line.
Item {
    id: root

    required property var window

    visible: icons.count > 0
    implicitWidth: icons.implicitWidth + 13
    implicitHeight: 24

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: 1
        height: 18
        color: Theme.faded(Theme.indigo, 0.5)
    }

    TrayIcons {
        id: icons
        x: 13
        anchors.verticalCenter: parent.verticalCenter
        window: root.window
        spacing: 7
        iconSize: 16
    }
}
