import QtQuick
import qs.widgets

// The tray: application icons in a hollow ruled in gold.
Item {
    id: root

    required property var window

    visible: icons.count > 0
    implicitWidth: icons.implicitWidth + 16
    implicitHeight: 24

    Rectangle {
        anchors.fill: parent
        radius: 2
        color: Theme.faded(Theme.nightDeep, 0.6)
        border.width: 1
        border.color: Theme.faded(Theme.gold, 0.3)
    }

    TrayIcons {
        id: icons
        anchors.centerIn: parent
        window: root.window
        spacing: 7
        iconSize: 16
    }
}
