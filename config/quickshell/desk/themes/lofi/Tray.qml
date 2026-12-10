import QtQuick
import qs.widgets

// The tray: application icons in a shaded hollow.
Item {
    id: root

    required property var window

    visible: icons.count > 0
    implicitWidth: icons.implicitWidth + 16
    implicitHeight: 24

    Rectangle {
        anchors.fill: parent
        radius: 6
        color: Qt.rgba(0, 0, 0, 0.3)
        border.width: 1
        border.color: Theme.faded(Theme.duskDeep, 0.3)
    }

    TrayIcons {
        id: icons
        anchors.centerIn: parent
        window: root.window
        spacing: 7
        iconSize: 16
    }
}
