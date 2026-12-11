import QtQuick
import qs.widgets

// The tray: application icons in a square-cornered recess edged in petrol.
Item {
    id: root

    required property var window

    visible: icons.count > 0
    implicitWidth: icons.implicitWidth + 16
    implicitHeight: 22

    Rectangle {
        anchors.fill: parent
        color: Theme.joint
        border.width: 1
        border.color: Theme.tealDeep
    }

    TrayIcons {
        id: icons
        anchors.centerIn: parent
        window: root.window
        spacing: 7
        iconSize: 16
    }
}
