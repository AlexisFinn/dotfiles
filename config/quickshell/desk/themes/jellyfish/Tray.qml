import QtQuick
import qs.widgets

// The tray: application icons in a dark recess of the housing.
Item {
    id: root

    required property var window

    visible: icons.count > 0
    implicitWidth: icons.implicitWidth + 14
    implicitHeight: 22

    Rectangle {
        anchors.fill: parent
        color: Theme.hollow
        border.width: 1
        border.color: Theme.suitLight
    }

    TrayIcons {
        id: icons
        anchors.centerIn: parent
        window: root.window
        spacing: 7
        iconSize: 16
    }
}
